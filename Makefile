.PHONY: build test clean run build-auth build-post build-gateway

# Variables
BINARY_DIR=bin

# Default target
all: test build

# Build all services
build: build-auth build-post build-gateway

build-auth:
	@echo "Building Auth Service..."
	go build -o $(BINARY_DIR)/auth-service ./services/auth

build-post:
	@echo "Building Post Service..."
	go build -o $(BINARY_DIR)/post-service ./services/post

build-gateway:
	@echo "Building Gateway Service..."
	go build -o $(BINARY_DIR)/gateway-service ./services/gateway

# Run tests
test:
	@echo "Running tests..."
	go test -v ./...

# Clean build artifacts
clean:
	@echo "Cleaning..."
	docker compose down -v
	rm -rf $(BINARY_DIR)

# Run with Docker Compose
run:
	@echo "Starting services with Docker Compose..."
	docker compose up -d --build --force-recreate
