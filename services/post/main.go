package main

import (
	"blog-microservices/pkg/db"
	"log"
	"os"

	"github.com/gin-gonic/gin"
)

func main() {
	dsn := db.BuildDSN(
		os.Getenv("MYSQL_USER"),
		os.Getenv("MYSQL_PASSWORD"),
		os.Getenv("MYSQL_HOST"),
		os.Getenv("MYSQL_PORT"),
		os.Getenv("MYSQL_DATABASE"),
	)

	database, err := db.Connect(dsn)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}

	// Migrate the schema
	database.AutoMigrate(&Post{})

	repo := NewRepository(database)
	handler := NewHandler(repo)

	r := gin.Default()
	handler.RegisterRoutes(r)
	r.Static("/uploads", "./uploads")

	port := os.Getenv("PORT")
	if port == "" {
		port = "3002"
	}

	log.Printf("Post service running on port %s", port)
	if err := r.Run(":" + port); err != nil {
		log.Fatalf("Failed to run server: %v", err)
	}
}
