#!/bin/bash

# Base URL - adjust port if needed (Service is directly on 3002, Gateway on 3003)
# Based on main.go, Post service runs on 3002 by default, but Gateway maps it.
# Let's test the Service directly first to isolate issues, or Gateway if running via docker-compose.
# The user's frontend uses localhost:3003 (Gateway).

URL="http://localhost:3003/posts/upload"
LOGIN_URL="http://localhost:3003/auth/login"

# 1. Create a dummy image file
echo "Creating dummy image..."
convert -size 100x100 xc:red test_image.png 2>/dev/null || touch test_image.png # Fallback if convert not installed

# 2. Login to get token (Test User)
echo "Logging in..."
# Adjust credentials as needed for your local env
TOKEN=$(curl -s -X POST $LOGIN_URL \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser", "password":"password"}' | jq -r '.token')

if [ "$TOKEN" == "null" ] || [ -z "$TOKEN" ]; then
    echo "Login failed or jq not installed. Please install jq and check credentials."
    echo "Trying with manually provided token if you have one..."
else
    echo "Login successful. Token acquired."
fi

# 3. Upload File
echo "Uploading file to $URL..."
curl -X POST $URL \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: multipart/form-data" \
  -F "images=@test_image.png" -v

echo -e "\n\nDone."
rm test_image.png
