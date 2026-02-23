package models

import (
	"time"

	"gorm.io/gorm"
)

type OrderItem struct {
	ID        uint           `gorm:"primaryKey" json:"id"`
	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"deleted_at,omitempty" swaggertype:"string"`
	OrderID   uint           `json:"order_id"`
	AnimalID  uint           `json:"animal_id"`
	Quantity  int            `json:"quantity"`

	Animal Animal `gorm:"foreignKey:AnimalID" json:"animal,omitempty"`
}
