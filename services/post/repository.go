package main

import "gorm.io/gorm"

type Repository interface {
	CreatePost(post *Post) error
	GetPosts() ([]Post, error)
}

type repository struct {
	db *gorm.DB
}

func NewRepository(db *gorm.DB) Repository {
	return &repository{db: db}
}

func (r *repository) CreatePost(post *Post) error {
	return r.db.Create(post).Error
}

func (r *repository) GetPosts() ([]Post, error) {
	var posts []Post
	err := r.db.Find(&posts).Error
	return posts, err
}
