#!/bin/bash

BASE_URL="http://localhost:3003"
LOGIN_URL="$BASE_URL/auth/login"
POSTS_URL="$BASE_URL/posts"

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

# 2. Create Post
echo "Creating post..."
CREATE_RES=$(curl -s -X POST $POSTS_URL \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Delete Me", "content":"This post should be deleted"}')

POST_ID=$(echo $CREATE_RES | jq -r '.id')
echo "Created Post ID: $POST_ID"

if [ "$POST_ID" == "null" ]; then
    echo "Failed to create post."
    echo $CREATE_RES
    exit 1
fi

# 3. Delete Post
echo "Deleting post $POST_ID..."
DELETE_RES=$(curl -v -X DELETE "$POSTS_URL/$POST_ID" \
  -H "Authorization: Bearer $TOKEN")

echo ""
echo "Delete Response:"
echo $DELETE_RES

# 4. Verify Deletion
echo "Verifying deletion..."
GET_RES=$(curl -s -w "%{http_code}" -o /dev/null -X GET "$POSTS_URL/$POST_ID")
if [ "$GET_RES" == "404" ]; then
    echo "Success: Post $POST_ID was deleted (404 Not Found)."
else
    echo "Failure: Post $POST_ID still exists (HTTP $GET_RES)."
fi
