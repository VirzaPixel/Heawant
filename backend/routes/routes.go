package routes

import (
	"kurban-backend/controllers"
	"kurban-backend/middleware"

	"github.com/gin-gonic/gin"
)

func SetupRoutes(r *gin.Engine) {
	// =====================
	// PUBLIC
	// =====================
	r.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "message": "Backend is running and updated"})
	})
	r.POST("/register", controllers.Register)
	r.POST("/register-with-ktp", controllers.RegisterWithKTP)
	r.POST("/login", controllers.Login)
	r.POST("/verify-ktp/:id", controllers.VerifyKTP)

	r.GET("/animals", controllers.GetAnimals)
	r.GET("/animals/:id", controllers.GetAnimal)

	// =====================
	// AUTH (USER & ADMIN)
	// =====================
	auth := r.Group("/")
	auth.Use(middleware.AuthMiddleware())
	{
		// 👤 PROFILE ROUTES
		auth.GET("/profile", controllers.GetProfile)
		auth.PUT("/profile", controllers.UpdateProfile)

		// 📄 KTP VERIFICATION (USER)
		auth.POST("/ktp/submit", controllers.SubmitKTP)

		// ORDER (USER)
		auth.POST("/orders", controllers.CreateOrder)
		auth.GET("/orders/me", controllers.GetMyOrders)
		auth.GET("/orders/:id", controllers.GetOrderDetail)
		auth.PUT("/orders/cancel/:id", controllers.CancelOrder)

		// CHAT ROUTES (USER) - SEDERHANA
		auth.POST("/chat", controllers.SendChat)
		auth.GET("/chat/order/:order_id", controllers.GetChatByOrder)

	}

	// =====================
	// ADMIN ONLY
	// =====================
	admin := r.Group("/admin")
	admin.Use(middleware.AuthMiddleware(), middleware.RoleMiddleware("admin"))
	{
		// ANIMAL
		admin.POST("/animals", controllers.CreateAnimal)
		admin.PUT("/animals/:id", controllers.UpdateAnimal)
		admin.DELETE("/animals/:id", controllers.DeleteAnimal)

		// ORDER (ADMIN FLOW)
		admin.GET("/orders", controllers.GetAllOrders)
		admin.PATCH("/orders/:id/accept", controllers.AcceptOrder)
		admin.PATCH("/orders/:id/reject", controllers.RejectOrder)
		admin.GET("/orders/:id", controllers.GetOrderDetailAdmin)

		// KTP VERIFICATION (ADMIN)
		admin.GET("/ktp/all", controllers.GetAllVerifications)
		admin.GET("/ktp/pending", controllers.GetPendingVerifications)
		admin.PATCH("/ktp/:id/approve", controllers.ApproveKTPVerification)
		admin.PATCH("/ktp/:id/reject", controllers.RejectKTPVerification)

		// ADMIN CHAT
		admin.GET("/chats", controllers.GetChatUsers)
		admin.GET("/chats/user/:userId", controllers.GetUserChats)
		admin.POST("/chats/reply", controllers.AdminReply)
	}
}
