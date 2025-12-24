#!/bin/bash

BASE_URL="http://localhost:3003"
LOGIN_URL="$BASE_URL/auth/login"
POSTS_URL="$BASE_URL/posts"
UPLOAD_URL="$BASE_URL/posts/upload"
UPLOADS_DIR="./services/post/uploads"

# Ensure uploads dir exists (on host)
mkdir -p $UPLOADS_DIR

# 0. Create a dummy image file
echo "fake image content" > dummy_image.jpg

# 1. Login
echo "Logging in..."
TOKEN=$(curl -s -X POST $LOGIN_URL \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com", "password":"password"}' | jq -r '.token')

if [ "$TOKEN" == "null" ] || [ -z "$TOKEN" ]; then
    echo "Login failed. Attempting to register testuser..."
    curl -s -X POST "$BASE_URL/auth/register" \
      -H "Content-Type: application/json" \
      -d '{"username":"testuser", "password":"password", "email":"test@example.com"}'
    
    TOKEN=$(curl -s -X POST $LOGIN_URL \
      -H "Content-Type: application/json" \
      -d '{"email":"test@example.com", "password":"password"}' | jq -r '.token')
fi

if [ -z "$TOKEN" ] || [ "$TOKEN" == "null" ]; then
    echo "Could not login."
    exit 1
fi

echo "Token acquired."

# 2. Upload Image
echo "Uploading image..."
UPLOAD_RES=$(curl -s -X POST $UPLOAD_URL \
  -H "Authorization: Bearer $TOKEN" \
  -F "images=@dummy_image.jpg")

IMAGE_PATH=$(echo $UPLOAD_RES | jq -r '.images[0]')
echo "Uploaded Image Path: $IMAGE_PATH"

if [ "$IMAGE_PATH" == "null" ] || [ -z "$IMAGE_PATH" ]; then
    echo "Failed to upload image."
    exit 1
fi

# Extract filename from path (uploads/timestamp_dummy_image.jpg -> timestamp_dummy_image.jpg)
FILENAME=$(basename $IMAGE_PATH)

# 3. Verify Image Exists on Disk (Host Check)
if [ -f "$UPLOADS_DIR/$FILENAME" ]; then
    echo "Success: Image file found on disk at $UPLOADS_DIR/$FILENAME"
else
    echo "Failure: Image file NOT found on disk at $UPLOADS_DIR/$FILENAME"
    exit 1
fi

# 4. Create Post with Image
echo "Creating post..."
CREATE_RES=$(curl -s -X POST $POSTS_URL \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"title\":\"Delete Me Image\", \"content\":\"Post with image\", \"images\":[\"$IMAGE_PATH\"]}")

POST_ID=$(echo $CREATE_RES | jq -r '.id')
echo "Created Post ID: $POST_ID"

# 5. Delete Post
echo "Deleting post $POST_ID..."
curl -s -X DELETE "$POSTS_URL/$POST_ID" \
  -H "Authorization: Bearer $TOKEN"

# 6. Verify Image Deleted from Disk
echo "Verifying image deletion..."
if [ ! -f "$UPLOADS_DIR/$FILENAME" ]; then
    echo "Success: Image file was deleted from disk."
else
    echo "Failure: Image file STILL EXISTS on disk."
    exit 1
fi
