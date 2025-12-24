# Go Microservice Blog App

A microservices-based blog application built with Go, Gin, and GORM. It features a Gateway service, an Authentication service, and a Post service, orchestrated using Docker Compose.

## Architecture

*   **Gateway Service** (Port 3003): Entry point for all requests. Routes traffic to Auth and Post services.
*   **Auth Service** (Port 3001): Handles user registration and login (JWT).
*   **Post Service** (Port 3002): Handles creating and retrieving blog posts.
*   **MySQL**: Database for both services.
*   **phpMyAdmin** (Port 3004): Database management interface.

## Setup & Installation

1.  **Prerequisites**: Ensure you have Docker and Docker Compose installed.
2.  **Start Services**:
    ```bash
    docker-compose up -d --build
    ```
    This will build the Go binaries and start all containers.

## API Documentation

All requests should be sent to the Gateway URL: `http://localhost:3003`.

### 1. Authentication

#### Register
Create a new user account.

*   **Endpoint**: `POST /auth/register`
*   **Body** (JSON):
    *   `email` (string, required): User's email address.
    *   `password` (string, required): User's password (min 6 characters).
*   **Example**:
    ```json
    {
      "email": "user@example.com",
      "password": "secretpassword"
    }
    ```

#### Login
Authenticate and receive a JWT token.

*   **Endpoint**: `POST /auth/login`
*   **Body** (JSON):
    *   `email` (string, required): Registered email.
    *   `password` (string, required): Password.
*   **Response**:
    ```json
    {
      "token": "eyJhbGciOiJIUzI1Ni..."
    }
    ```

### 2. Posts (Protected)

**Important**: These endpoints require a trailing slash (`/`) and a valid JWT token in the `Authorization` header.

**Header**:
*   `Authorization`: `Bearer <your_token_here>`

#### Create Post
Create a new blog post.

*   **Endpoint**: `POST /posts/`
*   **Body** (JSON):
    *   `title` (string, required): Title of the post.
    *   `content` (string, required): Content of the post.
*   **Example**:
    ```json
    {
      "title": "My First Post",
      "content": "Hello world from microservices!"
    }
    ```

#### Get Posts
Retrieve all blog posts.

*   **Endpoint**: `GET /posts/`
*   **Response**:
    ```json
    [
      {
        "id": 1,
        "title": "My First Post",
        "content": "Hello world from microservices!",
        "author_id": 1,
        "created_at": "..."
      }
    ]
    ```

## Testing

### Automated Test Script
A convenient script `test_api.sh` is provided to run a full flow test (Register -> Login -> Create Post -> Get Posts).

```bash
chmod +x test_api.sh
./test_api.sh
```

### Manual Testing with cURL

**1. Register**
```bash
curl -X POST http://localhost:3003/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'
```

**2. Login & Save Token**
```bash
TOKEN=$(curl -s -X POST http://localhost:3003/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}' | jq -r .token)
echo $TOKEN
```

**3. Create Post (Note the trailing slash)**
```bash
curl -X POST http://localhost:3003/posts/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title": "Manual Post", "content": "Checking manual curl"}'
```

**4. Get Posts**
```bash
curl -X GET http://localhost:3003/posts/ \
  -H "Authorization: Bearer $TOKEN"
```
