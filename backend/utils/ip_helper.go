package utils

import (
	"bufio"
	"fmt"
	"net"
	"os"
	"strings"
)

// GetLocalIP returns the first non-loopback local IPv4 address, prioritizing Wi-Fi
func GetLocalIP() (string, error) {
	interfaces, err := net.Interfaces()
	if err != nil {
		return "", err
	}

	var fallbackIP string

	// Prefer interfaces with "wi-fi" or "wireless" in their name
	for _, iface := range interfaces {
		name := strings.ToLower(iface.Name)
		isWifi := strings.Contains(name, "wi-fi") || strings.Contains(name, "wireless") || strings.Contains(name, "wlan")

		addrs, err := iface.Addrs()
		if err != nil {
			continue
		}

		for _, address := range addrs {
			if ipnet, ok := address.(*net.IPNet); ok && !ipnet.IP.IsLoopback() {
				ip := ipnet.IP.To4()
				if ip != nil {
					// Filter out APIPA addresses (169.254.x.x)
					if ip[0] == 169 && ip[1] == 254 {
						continue
					}

					if isWifi {
						return ip.String(), nil
					}
					if fallbackIP == "" {
						fallbackIP = ip.String()
					}
				}
			}
		}
	}

	if fallbackIP != "" {
		return fallbackIP, nil
	}
	return "", fmt.Errorf("no local IP address found")
}

// UpdateEnvIP updates the BASE_URL in .env files for both backend and frontend
func UpdateEnvIP() {
	ip, err := GetLocalIP()
	if err != nil {
		fmt.Printf("⚠️  Warning: Could not detect local IP: %v\n", err)
		return
	}

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	backendEnvPath := ".env"
	frontendEnvPath := "../frontend/flutter_heawant/assets/.env"

	// Update Backend .env
	updateEnvFile(backendEnvPath, "BASE_URL", fmt.Sprintf("%s:%s", ip, port))

	// Update Frontend .env (with http:// prefix)
	updateEnvFile(frontendEnvPath, "BASE_URL", fmt.Sprintf("http://%s:%s", ip, port))

	fmt.Printf("🚀 IP Detected: %s\n", ip)
	fmt.Printf("📝 Updated BASE_URL in backend and frontend .env files\n")
}

func updateEnvFile(filename string, key string, value string) {
	file, err := os.Open(filename)
	if err != nil {
		// If file doesn't exist, we skip or handle accordingly
		return
	}
	defer file.Close()

	var lines []string
	scanner := bufio.NewScanner(file)
	found := false
	for scanner.Scan() {
		line := scanner.Text()
		if strings.HasPrefix(line, key+"=") {
			lines = append(lines, fmt.Sprintf("%s=%s", key, value))
			found = true
		} else {
			lines = append(lines, line)
		}
	}

	if !found {
		lines = append(lines, fmt.Sprintf("%s=%s", key, value))
	}

	if err := scanner.Err(); err != nil {
		return
	}

	output := strings.Join(lines, "\n")
	err = os.WriteFile(filename, []byte(output), 0644)
	if err != nil {
		fmt.Printf("⚠️  Warning: Could not write to %s: %v\n", filename, err)
	}
}
