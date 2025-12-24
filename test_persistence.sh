#!/bin/bash

BASE_URL="http://localhost:3003"
LOGIN_URL="$BASE_URL/auth/login"
UPLOAD_URL="$BASE_URL/posts/upload"
SERVICE_NAME="post_service" # Container name from docker-compose

# 1. Login
echo "Logging in..."
TOKEN=$(curl -s -X POST $LOGIN_URL \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com", "password":"password"}' | jq -r '.token')

if [ -z "$TOKEN" ] || [ "$TOKEN" == "null" ]; then
    echo "Login failed. Ensure testuser exists."
    exit 1
fi

# 2. Create Dummy Image
echo "Creating dummy image..."
echo "fake image content" > test_persist.txt

# 3. Upload Image
echo "Uploading image..."
UPLOAD_RES=$(curl -s -X POST $UPLOAD_URL \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: multipart/form-data" \
  -F "images=@test_persist.txt")

IMG_PATH=$(echo $UPLOAD_RES | jq -r '.images[0]')
echo "Uploaded image path: $IMG_PATH"

if [ -z "$IMG_PATH" ] || [ "$IMG_PATH" == "null" ]; then
    echo "Upload failed."
    rm test_persist.txt
    exit 1
fi

# 4. Restart Service
echo "Restarting post-service..."
docker restart $SERVICE_NAME
sleep 5 # Wait for service to start

# 5. Verify Image Existence
echo "Verifying image availability..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/posts/$IMG_PATH")

if [ "$HTTP_CODE" == "200" ]; then
    echo "SUCCESS: Image persisted after restart."
else
    echo "FAILURE: Image not found (HTTP $HTTP_CODE)."
fi

rm test_persist.txt
