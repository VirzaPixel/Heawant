package main

import (
	"fmt"
	"kurban-backend/config"
	_ "kurban-backend/docs"
	"kurban-backend/logger"
	"kurban-backend/models"
	"kurban-backend/routes"
	"kurban-backend/utils"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
	swaggerFiles "github.com/swaggo/files"
	ginSwagger "github.com/swaggo/gin-swagger"
)

// @title HeaWant - Kurban Backend API
// @version 1.0
// @description API Documentation for HeaWant Kurban Platform - A comprehensive qurban/kurban ordering and management system
// @termsOfService http://swagger.io/terms/

// @contact.name API Support
// @contact.email support@heawant.com

// @license.name MIT
// @license.url https://opensource.org/licenses/MIT

// @host localhost:8080
// @BasePath /

// @securityDefinitions.apikey BearerAuth
// @in header
// @name Authorization
// @description Masukkan token JWT Anda. Format: "Bearer {token}"

func main() {
	// 1. Load environment variables
	if err := godotenv.Load(); err != nil {
		fmt.Println("Warning: .env file not found, using system environment variables")
	}

	// 1a. Automatically update IP in .env
	utils.UpdateEnvIP()

	// 2. Initialize Database
	config.ConnectDB()

	// 3. Run Auto Migrations
	if config.DB != nil {
		fmt.Println("⏳ Running auto-migrations...")
		migrateModels := []interface{}{
			&models.User{},
			&models.Animal{},
			&models.Order{},
			&models.Chat{},
			&models.OrderItem{},
		}

		for _, model := range migrateModels {
			if err := config.DB.AutoMigrate(model); err != nil {
				logger.Error(fmt.Sprintf("Auto-migration failed for model %T: %v", model, err))
			}
		}
		fmt.Println("✅ Auto-migrations completed")
	} else {
		fmt.Println("⚠️  Skipping auto-migrations (No database connection)")
	}

	// 4. Setup Gin Engine
	gin.SetMode(os.Getenv("GIN_MODE"))
	if os.Getenv("GIN_MODE") == "" {
		gin.SetMode(gin.ReleaseMode)
	}

	r := gin.New()

	// 5. Setup Middleware
	r.Use(gin.Recovery())
	r.Use(logger.GinLoggerMiddleware())

	// CUSTOM CORS MIDDLEWARE
	r.Use(func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Content-Length, Accept-Encoding, Authorization, X-CSRF-Token, X-Requested-With, Accept, Origin, Cache-Control")
		c.Writer.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS, GET, PUT, DELETE, PATCH")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	})

	// 6. Setup Static Routes
	r.Static("/uploads", "./uploads")

	// 7. Setup Swagger Documentation
	r.GET("/swagger/*any", ginSwagger.WrapHandler(swaggerFiles.Handler))

	// 8. Setup API Routes
	routes.SetupRoutes(r)

	// 9. Start Server
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	logger.Success("Server running on port " + port)
	fmt.Printf("➜ Documentation: http://localhost:%s/swagger/index.html\n", port)

	if err := r.Run(":" + port); err != nil {
		logger.Error(fmt.Sprintf("Failed to start server: %v", err))
		os.Exit(1)
	}
}
