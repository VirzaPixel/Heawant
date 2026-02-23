package logger

import (
	"fmt"
	"time"

	"github.com/fatih/color"
	"github.com/gin-gonic/gin"
)

var methodColors = map[string]*color.Color{
	"GET":    color.New(color.BgBlue, color.FgWhite),
	"POST":   color.New(color.BgMagenta, color.FgWhite),
	"PUT":    color.New(color.BgCyan, color.FgBlack),
	"DELETE": color.New(color.BgRed, color.FgWhite),
	"PATCH":  color.New(color.BgYellow, color.FgBlack),
}

func statusColor(code int) *color.Color {
	switch {
	case code >= 500:
		return color.New(color.FgRed)
	case code >= 400:
		return color.New(color.FgYellow)
	default:
		return color.New(color.FgGreen)
	}
}

// Badge pill shape
func makeBadge(method string) string {
	mc, ok := methodColors[method]
	if !ok {
		mc = color.New(color.BgWhite, color.FgBlack)
	}
	// Tambah spasi di kiri kanan agar terlihat pill
	return mc.Sprintf(" %s ", method)
}

func GinLoggerMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		path := c.Request.URL.Path
		method := c.Request.Method

		c.Next()

		code := c.Writer.Status()
		methodBadge := makeBadge(method)
		status := statusColor(code).Sprintf("%d", code)

		// Tambah gap antara badge dan path
		fmt.Printf("[%s] %s  %s  %s | %s\n",
			time.Now().Format("2006-01-02 15:04:05"),
			methodBadge,
			path,
			status,
			time.Since(start),
		)
	}
}


// Optional helpers
func Success(msg string) { color.New(color.FgGreen).Println("[SUCCESS]", msg) }
func Info(msg string) { color.New(color.FgHiBlue).Println("[INFO]", msg) }
func Error(msg string) { color.New(color.FgRed).Println("[ERROR]", msg) }
