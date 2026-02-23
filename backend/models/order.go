package models

import "time"

type OrderStatus string

const (
	Pending   OrderStatus = "pending"
	Accepted  OrderStatus = "accepted"
	Rejected  OrderStatus = "rejected"
	Cancelled OrderStatus = "cancelled"
)

type Order struct {
	ID         uint        `gorm:"primaryKey" json:"id"`
	UserID     uint        `json:"user_id"`
	Status     OrderStatus `gorm:"type:varchar(20);default:'pending'" json:"status"`
	OrderItems []OrderItem `gorm:"foreignKey:OrderID" json:"order_items"`
	User       User        `gorm:"foreignKey:UserID" json:"user"` // TAMBAHKAN
	CreatedAt  time.Time   `json:"created_at"`
	UpdatedAt  time.Time   `json:"updated_at"`
	TotalAmount float64    `json:"total_amount" gorm:"-"` // Gorm:"-" berarti tidak disimpan di DB
}