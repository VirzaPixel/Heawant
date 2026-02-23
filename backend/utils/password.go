package utils

import (
	"fmt"

	"golang.org/x/crypto/bcrypt"
)

// HashPassword generates a bcrypt hash from password
func HashPassword(password string) (string, error) {
	if password == "" {
		return "", fmt.Errorf("password cannot be empty")
	}
	
	bytes, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		return "", fmt.Errorf("failed to hash password: %v", err)
	}
	
	return string(bytes), nil
}

// CheckPassword compares plain password with hashed password
func CheckPassword(hashedPassword, password string) error {
	if hashedPassword == "" {
		return fmt.Errorf("hashed password is empty")
	}
	
	if password == "" {
		return fmt.Errorf("password is empty")
	}
	
	return bcrypt.CompareHashAndPassword([]byte(hashedPassword), []byte(password))
}