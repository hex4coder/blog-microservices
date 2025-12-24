package main

import "gorm.io/gorm"

type Repository interface {
	CreatePost(post *Post) error
	GetPosts() ([]Post, error)
	GetPostByID(id uint) (*Post, error)
	UpdatePost(post *Post) error
	DeletePost(id uint) error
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

func (r *repository) GetPostByID(id uint) (*Post, error) {
	var post Post
	err := r.db.First(&post, id).Error
	return &post, err
}

func (r *repository) UpdatePost(post *Post) error {
	return r.db.Save(post).Error
}

func (r *repository) DeletePost(id uint) error {
	return r.db.Delete(&Post{}, id).Error
}
