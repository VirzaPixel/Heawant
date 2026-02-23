package main

import (
	"fmt"
	"kurban-backend/config"
	"kurban-backend/models"
	"kurban-backend/utils"
	"log"
)

func main() {
	// 1. Initialize Database
	config.ConnectDB()

	// 1a. Automatically update IP (consistent with main.go)
	utils.UpdateEnvIP()

	if config.DB == nil {
		fmt.Println("❌ Error: Database not connected. Aborting cleanup.")
		return
	}

	fmt.Println("🧹 Cleaning up database data (Orders, Chats, and Users)...")

	// 1. Delete all Chats
	config.DB.Unscoped().Where("1 = 1").Delete(&models.Chat{})
	fmt.Println("   - Chats cleared")

	// 2. Delete all OrderItems & Orders
	config.DB.Unscoped().Where("1 = 1").Delete(&models.OrderItem{})
	config.DB.Unscoped().Where("1 = 1").Delete(&models.Order{})
	fmt.Println("   - Orders & Items cleared")

	// 3. Delete all users except ID 1
	result := config.DB.Unscoped().Where("id != ?", 1).Delete(&models.User{})

	if result.Error != nil {
		log.Fatal("❌ Failed to clean users:", result.Error)
	}

	fmt.Printf("✅ Success! Deleted %d user(s).\n", result.RowsAffected)
	fmt.Println("🚀 Database reset. Only Admin (ID: 1) remains.")
}
