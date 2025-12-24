#!/bin/bash

BASE_URL="http://localhost:3003"
EMAIL="test_$(date +%s)@example.com"
PASSWORD="password123"

echo "Testing API at $BASE_URL"
echo "-----------------------------------"

# 1. Register
echo "1. Registering user ($EMAIL)..."
REGISTER_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\": \"$EMAIL\", \"password\": \"$PASSWORD\"}")
echo "Response: $REGISTER_RESPONSE"
echo ""

# 2. Login
echo "2. Logging in..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\": \"$EMAIL\", \"password\": \"$PASSWORD\"}")
echo "Response: $LOGIN_RESPONSE"

# Extract Token (using grep/sed to avoid jq dependency, though jq is recommended)
TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | sed 's/"token":"//')

if [ -z "$TOKEN" ]; then
  echo "Error: Failed to extract token. Exiting."
  exit 1
fi
echo "Token: $TOKEN"
echo ""

# 3. Create Post
echo "3. Creating Post..."
CREATE_POST_RESPONSE=$(curl -s -X POST "$BASE_URL/posts/" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title": "Automated Post", "content": "This post was created by test_api.sh"}')
echo "Response: $CREATE_POST_RESPONSE"
echo ""

# 4. Get Posts
echo "4. Fetching Posts..."
GET_POSTS_RESPONSE=$(curl -s -X GET "$BASE_URL/posts/" \
  -H "Authorization: Bearer $TOKEN")
echo "Response: $GET_POSTS_RESPONSE"
echo ""

echo "-----------------------------------"
echo "Done."
