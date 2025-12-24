package main

import (
	"time"

	"gorm.io/gorm"
)

type Post struct {
	ID          uint           `gorm:"primaryKey" json:"id"`
	Title       string         `gorm:"not null" json:"title"`
	Content     string         `gorm:"not null" json:"content"`
	Images      []string       `gorm:"serializer:json" json:"images"`
	AuthorID    uint           `gorm:"not null" json:"author_id"`
	AuthorName  string         `json:"author_name"`
	AuthorEmail string         `json:"author_email"`
	CreatedAt   time.Time      `json:"created_at"`
	UpdatedAt   time.Time      `json:"updated_at"`
	DeletedAt   gorm.DeletedAt `gorm:"index" json:"-"`
}
