package models

import (
	"time"

	"gorm.io/gorm"
)

type User struct {
	ID                 uint           `gorm:"primaryKey" json:"id"`
	CreatedAt          time.Time      `json:"created_at"`
	UpdatedAt          time.Time      `json:"updated_at"`
	DeletedAt          gorm.DeletedAt `gorm:"index" json:"deleted_at,omitempty" swaggertype:"string"`
	Name               string         `json:"name"`
	Email              string         `gorm:"type:varchar(191);uniqueIndex" json:"email"`
	Password           string         `gorm:"type:varchar(255);not null" json:"password,omitempty"`
	Role               string         `json:"role"`
	IsVerified         bool           `gorm:"default:false" json:"is_verified"`
	NIK                string         `gorm:"type:varchar(16);uniqueIndex" json:"nik,omitempty"`
	KtpURL             string         `json:"ktp_url,omitempty"`
	VerificationStatus string         `gorm:"type:varchar(20);default:'pending'" json:"verification_status"` // pending, approved, rejected
}
