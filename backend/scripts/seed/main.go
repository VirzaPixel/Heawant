package main

import (
	"fmt"
	"kurban-backend/config"
	"kurban-backend/models"
	"kurban-backend/utils"
)

func main() {
	fmt.Println("🐐 Seeding animals data...")

	// Connect to database
	config.ConnectDB()

	// Automatically update IP (consistent with main.go)
	utils.UpdateEnvIP()

	if config.DB == nil {
		fmt.Println("❌ Error: Database not connected. Aborting seeding.")
		return
	}
	fmt.Println("🧹 Cleaning existing animals...")
	config.DB.Exec("DELETE FROM animals")
	config.DB.Exec("ALTER TABLE animals AUTO_INCREMENT = 1")

	// Create 10 sample animals with images
	fmt.Println("➕ Creating 10 sample animals...")
	animals := []models.Animal{
		{
			Name:     "Kambing Jawa Super Grade A",
			Type:     "kambing",
			Age:      2,
			Color:    "Coklat Putih",
			Body:     "Besar, Berisi, Sehat",
			Weight:   38.5,
			Height:   75.0,
			Price:    2850000,
			Stock:    8,
			ImageURL: "https://images.unsplash.com/photo-1551361414-6e8e4c9c8e1d?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Sapi Limousin Premium Quality",
			Type:     "sapi",
			Age:      3,
			Color:    "Hitam Putih",
			Body:     "Sangat Besar, Berotot",
			Weight:   480.0,
			Height:   145.0,
			Price:    23500000,
			Stock:    4,
			ImageURL: "https://images.unsplash.com/photo-1516466723877-e4ec1d736c8a?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Domba Garut Pilihan Unggul",
			Type:     "domba",
			Age:      1,
			Color:    "Putih Bersih",
			Body:     "Standard, Gemuk",
			Weight:   28.0,
			Height:   65.0,
			Price:    1950000,
			Stock:    12,
			ImageURL: "https://images.unsplash.com/photo-1564754539645-003e86b6a0b9?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Kambing Etawa F1 Super",
			Type:     "kambing",
			Age:      2,
			Color:    "Coklat Tua",
			Body:     "Tinggi, Langsing, Sehat",
			Weight:   42.0,
			Height:   90.0,
			Price:    3450000,
			Stock:    6,
			ImageURL: "https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Sapi Brahman Import Australia",
			Type:     "sapi",
			Age:      4,
			Color:    "Abu-abu Metalik",
			Body:     "Berotot, Kualitas Export",
			Weight:   520.0,
			Height:   155.0,
			Price:    29500000,
			Stock:    2,
			ImageURL: "https://images.unsplash.com/photo-1549319104-6c5c5c8c5c5c?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Kambing Boer Afrika Grade A",
			Type:     "kambing",
			Age:      2,
			Color:    "Putih Coklat",
			Body:     "Sangat Besar, Import",
			Weight:   45.0,
			Height:   85.0,
			Price:    4200000,
			Stock:    5,
			ImageURL: "https://images.unsplash.com/photo-1551410228-42d7c9ba5c76?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Domba Ekor Gemuk Premium",
			Type:     "domba",
			Age:      1,
			Color:    "Hitam",
			Body:     "Gemuk, Ekor Besar",
			Weight:   32.0,
			Height:   70.0,
			Price:    2250000,
			Stock:    10,
			ImageURL: "https://images.unsplash.com/photo-1587920143530-6575880f2c27?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Sapi Bali Asli Nusa Tenggara",
			Type:     "sapi",
			Age:      3,
			Color:    "Coklat Merah",
			Body:     "Kompak, Khas Bali",
			Weight:   350.0,
			Height:   130.0,
			Price:    18500000,
			Stock:    7,
			ImageURL: "https://images.unsplash.com/photo-1501700493788-fa1a4fc9fe62?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Kambing Kacang Lokal Unggulan",
			Type:     "kambing",
			Age:      1,
			Color:    "Hitam Putih",
			Body:     "Kecil, Cepat Besar",
			Weight:   25.0,
			Height:   60.0,
			Price:    1650000,
			Stock:    15,
			ImageURL: "https://images.unsplash.com/photo-1596736312690-58c45d463b5f?auto=format&fit=crop&w=800&q=80",
		},
		{
			Name:     "Sapi Simental F1 Super",
			Type:     "sapi",
			Age:      3,
			Color:    "Coklat Putih",
			Body:     "Hybrid, Pertumbuhan Cepat",
			Weight:   460.0,
			Height:   150.0,
			Price:    25500000,
			Stock:    3,
			ImageURL: "https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=800&q=80",
		},
	}

	for i, animal := range animals {
		config.DB.Create(&animal)
		fmt.Printf("✅ Added animal %d: %s (Price: %.0f, Stock: %d)\n",
			i+1, animal.Name, animal.Price, animal.Stock)
	}

	fmt.Println("\n🎉 Seeding completed! 10 animals added.")
	fmt.Println("🚀 Total animals in database:", len(animals))
}
