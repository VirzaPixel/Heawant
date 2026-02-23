package controllers

import (
	"net/http"

	"kurban-backend/config"
	"kurban-backend/models"

	"github.com/gin-gonic/gin"
)

// GetOrderDetail godoc
// @Summary Get order detail
// @Description Get detailed information about a specific order for the current user
// @Tags Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Order ID"
// @Success 200 {object} object{data=models.Order}
// @Failure 404 {object} object{error=string}
// @Router /orders/{id} [get]
func GetOrderDetail(c *gin.Context) {
	userID := c.GetUint("user_id")
	orderID := c.Param("id")

	var order models.Order
	if err := config.DB.
		Preload("OrderItems.Animal").
		Where("id = ? AND user_id = ?", orderID, userID).
		First(&order).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Order not found"})
		return
	}

	// Calculate total amount
	var totalAmount float64
	for _, item := range order.OrderItems {
		totalAmount += float64(item.Quantity) * item.Animal.Price
	}

	// Add total amount to response
	order.TotalAmount = totalAmount

	c.JSON(http.StatusOK, gin.H{
		"data": order,
	})
}

// CreateOrder godoc
// @Summary Create a new order
// @Description Create a new qurban order for an animal
// @Tags Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param order body object{animal_id=uint,quantity=int} true "Order Data"
// @Success 200 {object} object{message=string}
// @Failure 400 {object} object{error=string}
// @Failure 404 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /orders [post]
func CreateOrder(c *gin.Context) {
	userID := c.GetUint("user_id")

	var input struct {
		AnimalID uint `json:"animal_id"`
		Quantity int  `json:"quantity"`
	}

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid input"})
		return
	}

	tx := config.DB.Begin()

	var animal models.Animal
	if err := tx.First(&animal, input.AnimalID).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusNotFound, gin.H{"error": "animal not found"})
		return
	}

	if animal.Stock < input.Quantity {
		tx.Rollback()
		c.JSON(http.StatusBadRequest, gin.H{"error": "stock not enough"})
		return
	}

	order := models.Order{
		UserID: userID,
		Status: "pending",
	}
	if err := tx.Create(&order).Error; err != nil {
		tx.Rollback()
		c.JSON(500, gin.H{"error": "failed to create order"})
		return
	}

	item := models.OrderItem{
		OrderID:  order.ID,
		AnimalID: animal.ID,
		Quantity: input.Quantity,
	}
	if err := tx.Create(&item).Error; err != nil {
		tx.Rollback()
		c.JSON(500, gin.H{"error": "failed to create order item"})
		return
	}

	animal.Stock -= input.Quantity
	if err := tx.Save(&animal).Error; err != nil {
		tx.Rollback()
		c.JSON(500, gin.H{"error": "failed to update stock"})
		return
	}

	tx.Commit()

	c.JSON(http.StatusOK, gin.H{"message": "order created"})
}

// GetMyOrders godoc
// @Summary Get my orders
// @Description Get all orders for the current authenticated user
// @Tags Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Success 200 {array} models.Order
// @Router /orders/me [get]
func GetMyOrders(c *gin.Context) {
	userID := c.GetUint("user_id")

	var orders []models.Order
	config.DB.Preload("OrderItems.Animal").
		Where("user_id = ?", userID).
		Find(&orders)

	c.JSON(http.StatusOK, orders)
}

// CancelOrder godoc
// @Summary Cancel an order
// @Description Cancel a pending order and restore the animal stock
// @Tags Orders
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Order ID"
// @Success 200 {object} object{message=string,order=object{id=uint,status=string}}
// @Failure 400 {object} object{error=string}
// @Failure 404 {object} object{error=string}
// @Failure 500 {object} object{error=string}
// @Router /orders/cancel/{id} [put]
func CancelOrder(c *gin.Context) {
	userID := c.GetUint("user_id")
	orderID := c.Param("id")

	tx := config.DB.Begin()

	var order models.Order
	if err := tx.Where("id = ? AND user_id = ?", orderID, userID).First(&order).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusNotFound, gin.H{"error": "Order not found"})
		return
	}

	// Hanya order yang pending bisa dibatalkan
	if order.Status != "pending" {
		tx.Rollback()
		c.JSON(http.StatusBadRequest, gin.H{"error": "Only pending orders can be cancelled"})
		return
	}

	// Kembalikan stock
	var orderItems []models.OrderItem
	if err := tx.Where("order_id = ?", orderID).Find(&orderItems).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to get order items"})
		return
	}

	for _, item := range orderItems {
		var animal models.Animal
		if err := tx.First(&animal, item.AnimalID).Error; err != nil {
			tx.Rollback()
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to get animal"})
			return
		}

		animal.Stock += item.Quantity
		if err := tx.Save(&animal).Error; err != nil {
			tx.Rollback()
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to update stock"})
			return
		}
	}

	// Update status order menjadi cancelled
	order.Status = "cancelled"
	if err := tx.Save(&order).Error; err != nil {
		tx.Rollback()
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to cancel order"})
		return
	}

	tx.Commit()

	c.JSON(http.StatusOK, gin.H{
		"message": "Order cancelled successfully",
		"order": gin.H{
			"id":     order.ID,
			"status": order.Status,
		},
	})
}
