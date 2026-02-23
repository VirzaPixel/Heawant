package middleware

import (
	"fmt"
	"net/http"

	"github.com/gin-gonic/gin"
)

func RoleMiddleware(requiredRole string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// ✅ GUNAKAN KEY "user_role" (sama dengan auth_middleware)
		role, exists := c.Get("user_role")
		
		if !exists {
			fmt.Println("   ❌ Role not found in context")
			c.JSON(http.StatusForbidden, gin.H{
				"error": "Role not found in token",
			})
			c.Abort()
			return
		}
		
		if role != requiredRole {
			fmt.Println("   ❌ Role mismatch")
			c.JSON(http.StatusForbidden, gin.H{
				"error":         "Access denied",
				"required_role": requiredRole,
				"your_role":     role,
			})
			c.Abort()
			return
		}
		
		fmt.Println("   ✅ Role verified successfully")
		c.Next()
	}
}