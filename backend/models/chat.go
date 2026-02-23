package models

import (
	"time"
)

type Chat struct {
	ID         uint      `gorm:"primaryKey" json:"id"`
	OrderID    *uint     `json:"order_id" gorm:"default:NULL"` // NULL untuk chat umum
	SenderID   uint      `json:"sender_id"`
	ReceiverID uint      `json:"receiver_id"`
	Message    string    `json:"message"`
	ImageURL   string    `json:"image_url"`
	IsRead     bool      `json:"is_read" gorm:"default:false"`
	CreatedAt  time.Time `json:"created_at" gorm:"autoCreateTime"`

	// Relations (optional)
	Sender   User  `gorm:"foreignKey:SenderID" json:"sender,omitempty"`
	Receiver User  `gorm:"foreignKey:ReceiverID" json:"receiver,omitempty"`
	Order    Order `gorm:"foreignKey:OrderID" json:"order,omitempty"`
}
