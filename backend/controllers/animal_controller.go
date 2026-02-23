package controllers

import (
	"net/http"

	"kurban-backend/config"
	"kurban-backend/models"

	"github.com/gin-gonic/gin"
)

// GetAnimals godoc
// @Summary Get all animals
// @Description Get a list of all available animals for qurban
// @Tags Animals
// @Accept json
// @Produce json
// @Success 200 {array} models.Animal
// @Router /animals [get]
func GetAnimals(c *gin.Context) {
	var animals []models.Animal
	config.DB.Find(&animals)
	c.JSON(http.StatusOK, animals)
}

// GetAnimal godoc
// @Summary Get animal by ID
// @Description Get detailed information about a specific animal
// @Tags Animals
// @Accept json
// @Produce json
// @Param id path int true "Animal ID"
// @Success 200 {object} models.Animal
// @Failure 404 {object} object{error=string}
// @Router /animals/{id} [get]
func GetAnimal(c *gin.Context) {
	id := c.Param("id")

	var animal models.Animal
	if err := config.DB.First(&animal, id).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{
			"error": "animal not found",
		})
		return
	}

	c.JSON(http.StatusOK, animal)
}

// CreateAnimal godoc
// @Summary Create a new animal
// @Description Create a new animal (Admin only)
// @Tags Animals
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param animal body models.Animal true "Animal Data"
// @Success 200 {object} models.Animal
// @Router /admin/animals [post]
func CreateAnimal(c *gin.Context) {
	var animal models.Animal
	c.ShouldBindJSON(&animal)
	config.DB.Create(&animal)
	c.JSON(http.StatusOK, animal)
}

// UpdateAnimal godoc
// @Summary Update an animal
// @Description Update animal information (Admin only)
// @Tags Animals
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Animal ID"
// @Param animal body models.Animal true "Animal Data"
// @Success 200 {object} models.Animal
// @Failure 404 {object} object{error=string}
// @Router /admin/animals/{id} [put]
func UpdateAnimal(c *gin.Context) {
	id := c.Param("id")
	var animal models.Animal

	if err := config.DB.First(&animal, id).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "not found"})
		return
	}

	c.ShouldBindJSON(&animal)
	config.DB.Save(&animal)

	c.JSON(http.StatusOK, animal)
}

// DeleteAnimal godoc
// @Summary Delete an animal
// @Description Delete an animal from the system (Admin only)
// @Tags Animals
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param id path int true "Animal ID"
// @Success 200 {object} object{message=string}
// @Router /admin/animals/{id} [delete]
func DeleteAnimal(c *gin.Context) {
	id := c.Param("id")
	config.DB.Delete(&models.Animal{}, id)
	c.JSON(http.StatusOK, gin.H{"message": "deleted"})
}
