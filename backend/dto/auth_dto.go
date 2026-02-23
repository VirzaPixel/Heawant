package dto

type LoginRequest struct {
	Email    string `json:"email" binding:"required" example:"admin@example.com"`
	Password string `json:"password" binding:"required" example:"admin123"`
}

type UserResponse struct {
	ID                 uint   `json:"id" example:"1"`
	Name               string `json:"name" example:"John Doe"`
	Email              string `json:"email" example:"john@example.com"`
	Role               string `json:"role" example:"user"`
	IsVerified         bool   `json:"is_verified" example:"true"`
	VerificationStatus string `json:"verification_status" example:"approved"`
}

type LoginResponse struct {
	Message string       `json:"message" example:"login successful"`
	Token   string       `json:"token" example:"eyJhbGciOiJIUzI1NiI..."`
	User    UserResponse `json:"user"`
}

type RegisterRequest struct {
	Name     string `json:"name" binding:"required" example:"John Doe"`
	Email    string `json:"email" binding:"required" example:"john@example.com"`
	Password string `json:"password" binding:"required" example:"password123"`
}

type VerifyKTPResponse struct {
	Message string       `json:"message" example:"OCR completed successfully"`
	NIK     string       `json:"nik" example:"3201234567890001"`
	Token   string       `json:"token" example:"eyJhbGciOiJIUzI1NiI..."`
	User    UserResponse `json:"user"`
}
