package controllers

import (
	"fmt"
	"kurban-backend/config"
	"kurban-backend/models"
	"kurban-backend/services"
	"net/http"
	"os"

	"github.com/gin-gonic/gin"
)

/*
========================
SUBMIT KTP (USER)
========================
*/

// SubmitKTP godoc
// @Summary Submit KTP for verification
// @Description Upload KTP image for admin verification (authenticated users only)
// @Tags KTP Verification
// @Accept multipart/form-data
// @Produce json
// @Security BearerAuth
// @Param ktp formData file true "KTP Image"
// @Success 200 {object} object{message=string,user=object{id=uint,name=string,email=string,ktp_url=string,verification_status=string}}
// @Failure 400 {object} object{error=string}
// @Failure 404 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /ktp/submit [post]
func SubmitKTP(c *gin.Context) {
	userID := c.GetUint("user_id")

	file, err := c.FormFile("ktp")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "File KTP diperlukan"})
		return
	}

	// Create directory if not exists
	uploadDir := "uploads/ktp"
	if _, err := os.Stat(uploadDir); os.IsNotExist(err) {
		os.MkdirAll(uploadDir, 0755)
	}

	// Save file
	filePath := fmt.Sprintf("%s/user_%d_%s", uploadDir, userID, file.Filename)
	if err := c.SaveUploadedFile(file, filePath); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal menyimpan file KTP"})
		return
	}

	// 1. Perform OCR & NIK Extraction
	scanner := services.NewKTPScanner()
	nik, err := scanner.ScanKTP(filePath)
	if err != nil {
		// Clean up file if verification failed (don't leave junk files)
		os.Remove(filePath)
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// 2. Check for duplicate NIK
	var existingUser models.User
	if err := config.DB.Where("nik = ? AND id != ?", nik, userID).First(&existingUser).Error; err == nil {
		os.Remove(filePath)
		c.JSON(http.StatusConflict, gin.H{"error": "KTP ini sudah terdaftar dengan akun lain. Harap gunakan KTP asli Anda."})
		return
	}

	// Update user KTP URL and set status to pending
	var user models.User
	if err := config.DB.First(&user, userID).Error; err != nil {
		os.Remove(filePath)
		c.JSON(http.StatusNotFound, gin.H{"error": "User tidak ditemukan"})
		return
	}

	user.NIK = nik
	user.KtpURL = "/" + filePath
	user.VerificationStatus = "pending"
	config.DB.Save(&user)

	c.JSON(http.StatusOK, gin.H{
		"message": "KTP berhasil diupload. Data Anda akan diverifikasi dalam waktu 1x24 jam. Kami akan menghubungi Anda via email setelah verifikasi selesai.",
		"user": gin.H{
			"id":                  user.ID,
			"name":                user.Name,
			"email":               user.Email,
			"ktp_url":             user.KtpURL,
			"verification_status": user.VerificationStatus,
		},
	})
}

/*
========================
GET ALL PENDING KTP VERIFICATIONS (ADMIN)
========================
*/

// GetPendingVerifications godoc
// @Summary Get pending KTP verifications
// @Description Get list of users with pending KTP verification status (Admin only)
// @Tags KTP Verification
// @Accept json
// @Produce json
// @Security BearerAuth
// @Success 200 {object} object{success=bool,data=[]object{id=uint,name=string,email=string,ktp_url=string,verification_status=string,created_at=string}}
// @Failure 500 {object} object{error=string}
// @Router /admin/ktp/pending [get]
func GetPendingVerifications(c *gin.Context) {
	var users []models.User

	// Get all users with pending verification
	if err := config.DB.Where("verification_status = ?", "pending").Find(&users).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal mengambil data verifikasi"})
		return
	}

	// Format response
	var usersData []gin.H
	for _, user := range users {
		usersData = append(usersData, gin.H{
			"id":                  user.ID,
			"name":                user.Name,
			"email":               user.Email,
			"ktp_url":             user.KtpURL,
			"verification_status": user.VerificationStatus,
			"created_at":          user.CreatedAt,
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    usersData,
	})
}

/*
========================
GET ALL KTP VERIFICATIONS (ADMIN)
========================
*/

// GetAllVerifications godoc
// @Summary Get all KTP verifications
// @Description Get list of all users who have submitted KTP (Admin only)
// @Tags KTP Verification
// @Accept json
// @Produce json
// @Security BearerAuth
// @Success 200 {object} object{success=bool,data=[]object{id=uint,name=string,email=string,ktp_url=string,verification_status=string,created_at=string}}
// @Failure 500 {object} object{error=string}
// @Router /admin/ktp/all [get]
func GetAllVerifications(c *gin.Context) {
	var users []models.User

	// Get all users who have submitted KTP (ktp_url is not empty)
	if err := config.DB.Where("ktp_url != '' AND ktp_url IS NOT NULL").Find(&users).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal mengambil data verifikasi"})
		return
	}

	// Format response
	var usersData []gin.H
	for _, user := range users {
		usersData = append(usersData, gin.H{
			"id":                  user.ID,
			"name":                user.Name,
			"email":               user.Email,
			"ktp_url":             user.KtpURL,
			"verification_status": user.VerificationStatus,
			"created_at":          user.CreatedAt,
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    usersData,
	})
}

/*
========================
APPROVE KTP VERIFICATION (ADMIN)
========================
*/

// ApproveKTPVerification godoc
// @Summary Approve KTP verification
// @Description Approve a user's KTP verification (Admin only)
// @Tags KTP Verification
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "User ID"
// @Success 200 {object} object{success=bool,message=string,user=object{id=uint,name=string,email=string,is_verified=bool,verification_status=string}}
// @Failure 404 {object} object{error=string}
// @Router /admin/ktp/{id}/approve [patch]
func ApproveKTPVerification(c *gin.Context) {
	userID := c.Param("id")

	var user models.User
	if err := config.DB.First(&user, userID).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "User tidak ditemukan"})
		return
	}

	// Update verification status
	user.IsVerified = true
	user.VerificationStatus = "approved"
	config.DB.Save(&user)

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Verifikasi KTP berhasil disetujui",
		"user": gin.H{
			"id":                  user.ID,
			"name":                user.Name,
			"email":               user.Email,
			"is_verified":         user.IsVerified,
			"verification_status": user.VerificationStatus,
		},
	})
}

/*
========================
REJECT KTP VERIFICATION (ADMIN)
========================
*/

// RejectKTPVerification godoc
// @Summary Reject KTP verification
// @Description Reject a user's KTP verification with optional reason (Admin only)
// @Tags KTP Verification
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "User ID"
// @Param reason body object{reason=string} false "Rejection Reason"
// @Success 200 {object} object{success=bool,message=string,reason=string,user=object{id=uint,name=string,email=string,is_verified=bool,verification_status=string}}
// @Failure 404 {object} object{error=string}
// @Router /admin/ktp/{id}/reject [patch]
func RejectKTPVerification(c *gin.Context) {
	userID := c.Param("id")

	var input struct {
		Reason string `json:"reason"`
	}

	// Get reject reason (optional)
	c.ShouldBindJSON(&input)

	var user models.User
	if err := config.DB.First(&user, userID).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "User tidak ditemukan"})
		return
	}

	// Update verification status
	user.IsVerified = false
	user.VerificationStatus = "rejected"
	config.DB.Save(&user)

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Verifikasi KTP ditolak",
		"reason":  input.Reason,
		"user": gin.H{
			"id":                  user.ID,
			"name":                user.Name,
			"email":               user.Email,
			"is_verified":         user.IsVerified,
			"verification_status": user.VerificationStatus,
		},
	})
}
