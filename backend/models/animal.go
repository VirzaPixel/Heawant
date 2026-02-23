package models

import (
	"time"

	"gorm.io/gorm"
)

type Animal struct {
	ID        uint           `gorm:"primaryKey" json:"id"`
	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"deleted_at,omitempty" swaggertype:"string"`
	Name      string         `gorm:"not null" json:"name"`
	Type      string         `gorm:"not null" json:"type"`
	Age       int            `json:"age"`
	Color     string         `json:"color"`
	Body      string         `json:"body"`
	Weight    float64        `json:"weight"`
	Height    float64        `json:"height"`
	Price     float64        `gorm:"not null" json:"price"`
	Stock     int            `gorm:"not null" json:"stock"`
	ImageURL  string         `json:"imageUrl"`
}
