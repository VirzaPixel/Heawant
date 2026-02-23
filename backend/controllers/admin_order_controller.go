package controllers

import (
	"net/http"
	"strconv"

	"kurban-backend/config"
	"kurban-backend/models"

	"github.com/gin-gonic/gin"
)

/*
========================
GET ALL ORDERS (ADMIN)
========================
*/

// GetAllOrders godoc
// @Summary Get all orders
// @Description Get list of all orders with user and item details (Admin only)
// @Tags Admin - Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Success 200 {object} object{message=string,data=[]object,total=int}
// @Failure 500 {object} object{error=string}
// @Router /admin/orders [get]
func GetAllOrders(c *gin.Context) {
	var orders []models.Order

	// Preload all necessary relations
	if err := config.DB.
		Preload("User").
		Preload("OrderItems").
		Preload("OrderItems.Animal").
		Order("created_at DESC").
		Find(&orders).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to fetch orders",
		})
		return
	}

	// Calculate total amount for each order
	type OrderResponse struct {
		ID          uint               `json:"id"`
		UserID      uint               `json:"user_id"`
		Status      models.OrderStatus `json:"status"`
		TotalAmount float64            `json:"total_amount"`
		CreatedAt   string             `json:"created_at"`
		UpdatedAt   string             `json:"updated_at"`
		User        *models.User       `json:"user,omitempty"`
		OrderItems  []models.OrderItem `json:"order_items"`
	}

	var orderResponses []OrderResponse
	for _, order := range orders {
		var totalAmount float64
		for _, item := range order.OrderItems {
			totalAmount += float64(item.Quantity) * item.Animal.Price
		}

		orderResponses = append(orderResponses, OrderResponse{
			ID:          order.ID,
			UserID:      order.UserID,
			Status:      order.Status,
			TotalAmount: totalAmount,
			CreatedAt:   order.CreatedAt.Format("2006-01-02 15:04:05"),
			UpdatedAt:   order.UpdatedAt.Format("2006-01-02 15:04:05"),
			User:        &order.User,
			OrderItems:  order.OrderItems,
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Orders retrieved successfully",
		"data":    orderResponses,
		"total":   len(orderResponses),
	})
}

/*
========================
GET ORDER DETAIL (ADMIN)
========================
*/

// GetOrderDetailAdmin godoc
// @Summary Get order detail
// @Description Get detailed information about a specific order (Admin only)
// @Tags Admin - Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Order ID"
// @Success 200 {object} object{message=string,data=object}
// @Failure 400 {object} object{error=string}
// @Failure 404 {object} object{error=string}
// @Router /admin/orders/{id} [get]
func GetOrderDetailAdmin(c *gin.Context) {
	orderID := c.Param("id")

	// Validate order ID
	id, err := strconv.ParseUint(orderID, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "Invalid order ID",
		})
		return
	}

	var order models.Order
	if err := config.DB.
		Preload("OrderItems.Animal").
		Preload("User").
		Where("id = ?", id).
		First(&order).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{
			"error": "Order not found",
		})
		return
	}

	// Calculate total amount
	var totalAmount float64
	for _, item := range order.OrderItems {
		totalAmount += float64(item.Quantity) * item.Animal.Price
	}

	// Create detailed response
	response := gin.H{
		"message": "Order detail retrieved successfully",
		"data": gin.H{
			"id":           order.ID,
			"user_id":      order.UserID,
			"status":       order.Status,
			"total_amount": totalAmount,
			"created_at":   order.CreatedAt.Format("2006-01-02 15:04:05"),
			"updated_at":   order.UpdatedAt.Format("2006-01-02 15:04:05"),
			"user": gin.H{
				"id":    order.User.ID,
				"name":  order.User.Name,
				"email": order.User.Email,
			},
			"order_items": order.OrderItems,
		},
	}

	c.JSON(http.StatusOK, response)
}

/*
========================
ACCEPT ORDER (ADMIN)
========================
*/

// AcceptOrder godoc
// @Summary Accept an order
// @Description Accept a pending order (Admin only)
// @Tags Admin - Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Order ID"
// @Success 200 {object} object{message=string,data=object{id=uint,status=string}}
// @Failure 400 {object} object{error=string,current_status=string,message=string}
// @Failure 404 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /admin/orders/{id}/accept [patch]
func AcceptOrder(c *gin.Context) {
	orderID := c.Param("id")

	// Validate order ID
	id, err := strconv.ParseUint(orderID, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "Invalid order ID",
		})
		return
	}

	// Start transaction
	tx := config.DB.Begin()
	defer func() {
		if r := recover(); r != nil {
			tx.Rollback()
		}
	}()

	// Find order with items
	var order models.Order
	if err := tx.Preload("OrderItems").First(&order, id).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusNotFound, gin.H{
			"error": "Order not found",
		})
		return
	}

	// Check if order is in pending status
	if order.Status != models.Pending {
		tx.Rollback()
		c.JSON(http.StatusBadRequest, gin.H{
			"error":          "Cannot accept this order",
			"current_status": order.Status,
			"message":        "Only pending orders can be accepted",
		})
		return
	}

	// Update order status
	order.Status = models.Accepted
	if err := tx.Save(&order).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to accept order",
		})
		return
	}

	// Commit transaction
	if err := tx.Commit().Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to commit transaction",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Order accepted successfully",
		"data": gin.H{
			"id":     order.ID,
			"status": order.Status,
		},
	})
}

/*
========================
REJECT ORDER (ADMIN)
========================
*/

// RejectOrder godoc
// @Summary Reject an order
// @Description Reject a pending order and restore animal stock (Admin only)
// @Tags Admin - Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Order ID"
// @Success 200 {object} object{message=string,data=object{id=uint,status=string}}
// @Failure 400 {object} object{error=string,current_status=string,message=string}
// @Failure 404 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /admin/orders/{id}/reject [patch]
func RejectOrder(c *gin.Context) {
	orderID := c.Param("id")

	// Validate order ID
	id, err := strconv.ParseUint(orderID, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "Invalid order ID",
		})
		return
	}

	// Start transaction
	tx := config.DB.Begin()
	defer func() {
		if r := recover(); r != nil {
			tx.Rollback()
		}
	}()

	// Find order with items
	var order models.Order
	if err := tx.Preload("OrderItems").First(&order, id).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusNotFound, gin.H{
			"error": "Order not found",
		})
		return
	}

	// Check if order is in pending status
	if order.Status != models.Pending {
		tx.Rollback()
		c.JSON(http.StatusBadRequest, gin.H{
			"error":          "Cannot reject this order",
			"current_status": order.Status,
			"message":        "Only pending orders can be rejected",
		})
		return
	}

	// Restore stock for each order item
	for _, item := range order.OrderItems {
		var animal models.Animal
		if err := tx.First(&animal, item.AnimalID).Error; err != nil {
			tx.Rollback()
			c.JSON(http.StatusInternalServerError, gin.H{
				"error":     "Animal not found",
				"animal_id": item.AnimalID,
			})
			return
		}

		// Restore stock
		animal.Stock += item.Quantity
		if err := tx.Save(&animal).Error; err != nil {
			tx.Rollback()
			c.JSON(http.StatusInternalServerError, gin.H{
				"error":     "Failed to restore stock",
				"animal_id": item.AnimalID,
			})
			return
		}
	}

	// Update order status to rejected
	order.Status = models.Rejected
	if err := tx.Save(&order).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to reject order",
		})
		return
	}

	// Commit transaction
	if err := tx.Commit().Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to commit transaction",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Order rejected successfully and stock restored",
		"data": gin.H{
			"id":     order.ID,
			"status": order.Status,
		},
	})
}

/*
========================
GET ORDER STATISTICS (BONUS)
========================
*/
func GetOrderStatistics(c *gin.Context) {
	type Statistics struct {
		TotalOrders     int64   `json:"total_orders"`
		PendingOrders   int64   `json:"pending_orders"`
		AcceptedOrders  int64   `json:"accepted_orders"`
		RejectedOrders  int64   `json:"rejected_orders"`
		CancelledOrders int64   `json:"cancelled_orders"`
		TotalRevenue    float64 `json:"total_revenue"`
	}

	var stats Statistics

	// Count orders by status
	config.DB.Model(&models.Order{}).Count(&stats.TotalOrders)
	config.DB.Model(&models.Order{}).Where("status = ?", models.Pending).Count(&stats.PendingOrders)
	config.DB.Model(&models.Order{}).Where("status = ?", models.Accepted).Count(&stats.AcceptedOrders)
	config.DB.Model(&models.Order{}).Where("status = ?", models.Rejected).Count(&stats.RejectedOrders)
	config.DB.Model(&models.Order{}).Where("status = ?", models.Cancelled).Count(&stats.CancelledOrders)

	// Calculate total revenue from accepted orders
	var acceptedOrders []models.Order
	config.DB.
		Preload("OrderItems.Animal").
		Where("status = ?", models.Accepted).
		Find(&acceptedOrders)

	for _, order := range acceptedOrders {
		for _, item := range order.OrderItems {
			stats.TotalRevenue += float64(item.Quantity) * item.Animal.Price
		}
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Statistics retrieved successfully",
		"data":    stats,
	})
}
