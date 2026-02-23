package controllers

import (
	"crypto/sha256"
	"encoding/hex"
	"net/http"
	"os"
	"time"

	"fmt"
	"kurban-backend/config"
	"kurban-backend/dto"
	"kurban-backend/models"
	"kurban-backend/services"

	"github.com/gin-gonic/gin"
	"github.com/golang-jwt/jwt/v5"
)

/*
========================
UTILS
========================
*/
func hashSHA256(password string) string {
	hash := sha256.Sum256([]byte(password))
	return hex.EncodeToString(hash[:])
}

func generateToken(user models.User) (string, error) {
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.MapClaims{
		"user_id": user.ID,
		"email":   user.Email,
		"role":    user.Role,
		"exp":     time.Now().Add(24 * time.Hour).Unix(),
	})

	return token.SignedString([]byte(os.Getenv("JWT_SECRET")))
}

/*
========================
REGISTER
========================
*/

// Register godoc
// @Summary Register a new user
// @Description Register a new user account (KTP verification required after registration)
// @Tags Authentication
// @Accept json
// @Produce json
// @Param user body dto.RegisterRequest true "User Registration Data"
// @Success 200 {object} dto.LoginResponse
// @Failure 400 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /register [post]
func Register(c *gin.Context) {
	var input dto.RegisterRequest
	var user models.User

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Map DTO to Model
	user.Name = input.Name
	user.Email = input.Email
	user.Password = input.Password

	// Hash password
	user.Password = hashSHA256(user.Password)

	// Force role to "user" for registration
	user.Role = "user"

	// Set verification status to pending
	user.VerificationStatus = "pending"
	user.IsVerified = false

	if err := config.DB.Create(&user).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to register: " + err.Error()})
		return
	}

	c.JSON(http.StatusOK, dto.LoginResponse{
		Message: "Registrasi berhasil! Silakan upload KTP Anda untuk proses verifikasi.",
		User: dto.UserResponse{
			ID:                 user.ID,
			Name:               user.Name,
			Email:              user.Email,
			Role:               user.Role,
			VerificationStatus: user.VerificationStatus,
		},
	})
}

/*
========================
REGISTER WITH KTP (ONE-STEP)
========================
*/

// RegisterWithKTP godoc
// @Summary Register with KTP (One-Step)
// @Description Register a new user with KTP verification in one step using OCR
// @Tags Authentication
// @Accept multipart/form-data
// @Produce json
// @Param name formData string true "User Name"
// @Param email formData string true "Email"
// @Param password formData string true "Password"
// @Param ktp formData file true "KTP Image"
// @Success 200 {object} dto.VerifyKTPResponse
// @Failure 400 {object} object{error=string}
// @Failure 409 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /register-with-ktp [post]
func RegisterWithKTP(c *gin.Context) {
	name := c.PostForm("name")
	email := c.PostForm("email")
	password := c.PostForm("password")

	if name == "" || email == "" || password == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Name, email, and password are required"})
		return
	}

	// 1. Get KTP File
	file, err := c.FormFile("ktp")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "KTP image is required"})
		return
	}

	// Save to temporary path for OCR
	tempPath := "uploads/temp_" + email + "_" + file.Filename
	if err := c.SaveUploadedFile(file, tempPath); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to process KTP image"})
		return
	}
	defer os.Remove(tempPath)

	// 2. Perform OCR & NIK Extraction
	ktpScanner := services.NewKTPScanner()
	nik, err := ktpScanner.ScanKTP(tempPath)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Gagal membaca KTP: " + err.Error()})
		return
	}

	if nik == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "NIK tidak terdeteksi. Pastikan foto KTP jelas."})
		return
	}

	// 2.1 Check for duplicate NIK
	var existingUser models.User
	if err := config.DB.Where("nik = ?", nik).First(&existingUser).Error; err == nil {
		c.JSON(http.StatusConflict, gin.H{"error": "KTP ini sudah terdaftar dengan akun lain. Harap gunakan KTP asli Anda."})
		return
	}

	// 3. OCR Success -> Create User in DB
	hashedPassword := hashSHA256(password)

	// Save permanent file
	finalPath := "uploads/ktp_" + email + "_" + file.Filename
	if err := c.SaveUploadedFile(file, finalPath); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save KTP image"})
		return
	}

	user := models.User{
		Name:               name,
		Email:              email,
		Password:           hashedPassword,
		Role:               "user",
		IsVerified:         false,
		VerificationStatus: "pending",
		NIK:                nik,
		KtpURL:             finalPath,
	}

	if err := config.DB.Create(&user).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to register user: " + err.Error()})
		return
	}

	c.JSON(http.StatusOK, dto.VerifyKTPResponse{
		Message: "Registrasi dan pengiriman KTP berhasil! Mohon tunggu verifikasi admin sebelum login.",
		NIK:     nik,
		User: dto.UserResponse{
			ID:                 user.ID,
			Name:               user.Name,
			Email:              user.Email,
			Role:               user.Role,
			VerificationStatus: user.VerificationStatus,
		},
	})
}

/*
========================
LOGIN
========================
*/

// Login godoc
// @Summary User login
// @Description Authenticate a user and return a JWT token
// @Tags Authentication
// @Accept json
// @Produce json
// @Param credentials body dto.LoginRequest true "Login Credentials"
// @Success 200 {object} dto.LoginResponse
// @Failure 400 {object} object{error=string}
// @Failure 401 {object} object{error=string}
// @Failure 403 {object} object{error=string,message=string,verification_status=string}
// @Router /login [post]
func Login(c *gin.Context) {
	var input dto.LoginRequest
	var user models.User

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Find user by email
	if err := config.DB.Where("email = ?", input.Email).First(&user).Error; err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Email atau password salah"})
		return
	}

	// Hash input password and compare
	inputHash := hashSHA256(input.Password)
	if user.Password != inputHash {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Email atau password salah"})
		return
	}

	// Check verification status
	if !user.IsVerified || user.VerificationStatus != "approved" {
		c.JSON(http.StatusForbidden, gin.H{
			"error":               "Akun Anda belum diverifikasi",
			"message":             "Data KTP Anda sedang dalam proses verifikasi. Mohon tunggu 1x24 jam. Kami akan menghubungi Anda via email setelah verifikasi selesai.",
			"verification_status": user.VerificationStatus,
		})
		return
	}

	// Generate JWT token
	tokenString, err := generateToken(user)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to generate token"})
		return
	}

	c.JSON(http.StatusOK, dto.LoginResponse{
		Message: "login successful",
		Token:   tokenString,
		User: dto.UserResponse{
			ID:                 user.ID,
			Name:               user.Name,
			Email:              user.Email,
			Role:               user.Role,
			IsVerified:         user.IsVerified,
			VerificationStatus: user.VerificationStatus,
		},
	})
}

/*
========================
VERIFY KTP (MOCK ML)
========================
*/

// VerifyKTP godoc
// @Summary Verify KTP for existing user
// @Description Upload and verify KTP using OCR for an existing user
// @Tags Authentication
// @Accept multipart/form-data
// @Produce json
// @Param id path string true "User ID"
// @Param ktp formData file true "KTP Image"
// @Success 200 {object} dto.VerifyKTPResponse
// @Failure 400 {object} object{error=string}
// @Failure 404 {object} object{error=string}
// @Failure 409 {object} object{error=string}
// @Failure 422 {object} object{error=string}
// @Router /verify-ktp/{id} [post]
func VerifyKTP(c *gin.Context) {
	userId := c.Param("id")
	file, err := c.FormFile("ktp")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "No file uploaded"})
		return
	}

	// Buat direktori jika belum ada
	uploadDir := "uploads/ktp"
	if _, err := os.Stat(uploadDir); os.IsNotExist(err) {
		os.MkdirAll(uploadDir, 0755)
	}

	// Simpan file
	filePath := fmt.Sprintf("%s/%s_%s", uploadDir, userId, file.Filename)
	if err := c.SaveUploadedFile(file, filePath); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to save file"})
		return
	}

	// OCR & NIK Extraction
	scanner := services.NewKTPScanner()
	nik, err := scanner.ScanKTP(filePath)
	if err != nil {
		// Clean up file if verification failed (don't leave junk files)
		os.Remove(filePath)
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// CHECK DUPLICATE NIK
	var duplicateCheck models.User
	if err := config.DB.Where("nik = ? AND id != ?", nik, userId).First(&duplicateCheck).Error; err == nil {
		os.Remove(filePath)
		c.JSON(http.StatusConflict, gin.H{"error": "KTP ini sudah digunakan oleh akun lain. Satu KTP hanya untuk satu akun."})
		return
	}

	var user models.User
	if err := config.DB.First(&user, userId).Error; err != nil {
		os.Remove(filePath)
		c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
		return
	}

	// Update status verifikasi ke pending setelah OCR berhasil
	user.NIK = nik
	user.IsVerified = false
	user.VerificationStatus = "pending"
	user.KtpURL = "/" + filePath
	config.DB.Save(&user)

	c.JSON(http.StatusOK, dto.VerifyKTPResponse{
		Message: "Upload KTP berhasil! Data Anda sedang dalam proses verifikasi admin.",
		NIK:     nik,
		User: dto.UserResponse{
			ID:                 user.ID,
			Name:               user.Name,
			IsVerified:         user.IsVerified,
			VerificationStatus: user.VerificationStatus,
		},
	})
}
