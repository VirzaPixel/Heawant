package controllers

import (
	"fmt"
	"net/http"
	"path/filepath"
	"strconv"
	"time"

	"gorm.io/gorm"

	"kurban-backend/config"
	"kurban-backend/models"

	"github.com/gin-gonic/gin"
)

const ADMIN_ID uint = 1

// ==================== USER FUNCTIONS ====================

// SendChat godoc
// @Summary Send a chat message
// @Description Send a chat message to admin (with optional image and order reference)
// @Tags Chat
// @Accept multipart/form-data
// @Produce json
// @Security BearerAuth
// @Param order_id formData string false "Order ID (optional)"
// @Param message formData string true "Message text"
// @Param image formData file false "Image attachment (optional)"
// @Success 200 {object} object{success=bool,data=models.Chat}
// @Failure 403 {object} object{message=string}
// @Failure 500 {object} object{message=string}
// @Router /chat [post]
func SendChat(c *gin.Context) {
	userID := c.GetUint("user_id")

	orderIDStr := c.PostForm("order_id")
	message := c.PostForm("message")

	var orderID *uint
	if orderIDStr != "" && orderIDStr != "0" {
		id, err := strconv.ParseUint(orderIDStr, 10, 64)
		if err == nil {
			uID := uint(id)
			orderID = &uID
		}
	}

	// Validasi order milik user
	if orderID != nil && *orderID > 0 {
		var order models.Order
		if err := config.DB.
			Where("id = ? AND user_id = ?", *orderID, userID).
			First(&order).Error; err != nil {
			c.JSON(http.StatusForbidden, gin.H{"message": "Order not found or access denied"})
			return
		}
	}

	chat := models.Chat{
		SenderID:   userID,
		ReceiverID: ADMIN_ID,
		Message:    message,
		IsRead:     false,
		CreatedAt:  time.Now(),
		OrderID:    orderID,
	}

	// Handle Image Upload
	file, err := c.FormFile("image")
	if err == nil {
		filename := fmt.Sprintf("%d_%s", time.Now().UnixNano(), filepath.Base(file.Filename))
		path := filepath.Join("uploads", "chat", filename)
		if err := c.SaveUploadedFile(file, path); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"message": "Failed to save file"})
			return
		}
		chat.ImageURL = "/uploads/chat/" + filename
	}

	if err := config.DB.Create(&chat).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"message": "Failed to send chat"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    chat,
	})
}

// GetChatByOrder godoc
// @Summary Get chat messages by order
// @Description Get all chat messages for a specific order or general chat (order_id=0)
// @Tags Chat
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param order_id path string true "Order ID (use 0 for general chat)"
// @Success 200 {object} object{success=bool,data=[]models.Chat}
// @Failure 400 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /chat/order/{order_id} [get]
func GetChatByOrder(c *gin.Context) {
	userID := c.GetUint("user_id")
	orderIDStr := c.Param("order_id")

	orderID, err := strconv.ParseUint(orderIDStr, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid order ID"})
		return
	}

	var chats []models.Chat
	query := config.DB

	if orderID == 0 {
		query = query.Where(
			"order_id IS NULL AND (sender_id = ? OR receiver_id = ?)",
			userID, userID,
		)
	} else {
		query = query.Where(
			"(order_id = ? OR order_id IS NULL) AND "+
				"((sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?))",
			orderID, userID, ADMIN_ID, ADMIN_ID, userID,
		)
	}

	err = query.
		Preload("Sender", func(db *gorm.DB) *gorm.DB {
			return db.Select("id, name, email")
		}).
		Preload("Receiver", func(db *gorm.DB) *gorm.DB {
			return db.Select("id, name, email")
		}).
		Order("created_at ASC").
		Find(&chats).Error

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    chats,
	})
}

//
// ==================== ADMIN FUNCTIONS ====================
//

// GetChatUsers godoc
// @Summary Get list of users who have chatted
// @Description Get list of all users who have sent messages (Admin only)
// @Tags Admin - Chat
// @Accept json
// @Produce json
// @Security BearerAuth
// @Success 200 {object} object{success=bool,data=[]object{user_id=uint,user_name=string,user_email=string}}
// @Failure 500 {object} object{error=string}
// @Router /admin/chats [get]
func GetChatUsers(c *gin.Context) {
	type UserChat struct {
		UserID    uint   `json:"user_id"`
		UserName  string `json:"user_name"`
		UserEmail string `json:"user_email"`
	}

	var users []UserChat

	err := config.DB.Raw(`
		SELECT DISTINCT
			CASE
				WHEN c.sender_id = ? THEN c.receiver_id
				ELSE c.sender_id
			END AS user_id,
			u.name AS user_name,
			u.email AS user_email
		FROM chats c
		JOIN users u ON u.id = (
			CASE
				WHEN c.sender_id = ? THEN c.receiver_id
				ELSE c.sender_id
			END
		)
		WHERE c.sender_id = ? OR c.receiver_id = ?
		ORDER BY u.name
	`, ADMIN_ID, ADMIN_ID, ADMIN_ID, ADMIN_ID).Scan(&users).Error

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"success": true, "data": users})
}

// GetUserChats godoc
// @Summary Get chat messages with a specific user
// @Description Get all chat messages between admin and a specific user (Admin only)
// @Tags Admin - Chat
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param userId path string true "User ID"
// @Param order_id query string false "Order ID (optional filter)"
// @Success 200 {object} object{success=bool,data=[]models.Chat}
// @Failure 500 {object} object{error=string}
// @Router /admin/chats/user/{userId} [get]
func GetUserChats(c *gin.Context) {
	userID, _ := strconv.ParseUint(c.Param("userId"), 10, 64)

	orderIDStr := c.Query("order_id")
	var orderID uint64
	if orderIDStr != "" {
		orderID, _ = strconv.ParseUint(orderIDStr, 10, 64)
	}

	var chats []models.Chat
	query := config.DB

	if orderID > 0 {
		query = query.Where(
			"(order_id = ? OR order_id IS NULL) AND "+
				"((sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?))",
			orderID, ADMIN_ID, userID, userID, ADMIN_ID,
		)
	} else {
		query = query.Where(
			"order_id IS NULL AND "+
				"((sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?))",
			ADMIN_ID, userID, userID, ADMIN_ID,
		)
	}

	if err := query.Order("created_at ASC").Find(&chats).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"success": true, "data": chats})
}

// AdminReply godoc
// @Summary Admin reply to user
// @Description Send a reply message from admin to a user (with optional image and order reference)
// @Tags Admin - Chat
// @Accept multipart/form-data
// @Produce json
// @Security BearerAuth
// @Param user_id formData string true "User ID"
// @Param message formData string true "Message text"
// @Param order_id formData string false "Order ID (optional)"
// @Param image formData file false "Image attachment (optional)"
// @Success 200 {object} object{success=bool,data=models.Chat}
// @Failure 400 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /admin/chats/reply [post]
func AdminReply(c *gin.Context) {
	userIDStr := c.PostForm("user_id")
	message := c.PostForm("message")
	orderIDStr := c.PostForm("order_id")

	userID64, err := strconv.ParseUint(userIDStr, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user_id"})
		return
	}
	userID := uint(userID64)

	var orderID *uint
	if orderIDStr != "" && orderIDStr != "0" {
		id, err := strconv.ParseUint(orderIDStr, 10, 64)
		if err == nil {
			uID := uint(id)
			orderID = &uID
		}
	}

	chat := models.Chat{
		SenderID:   ADMIN_ID,
		ReceiverID: userID,
		Message:    message,
		IsRead:     false,
		CreatedAt:  time.Now(),
		OrderID:    orderID,
	}

	// Handle Image Upload
	file, err := c.FormFile("image")
	if err == nil {
		filename := fmt.Sprintf("%d_%s", time.Now().UnixNano(), filepath.Base(file.Filename))
		path := filepath.Join("uploads", "chat", filename)
		if err := c.SaveUploadedFile(file, path); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save file"})
			return
		}
		chat.ImageURL = "/uploads/chat/" + filename
	}

	if err := config.DB.Create(&chat).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"success": true, "data": chat})
}
