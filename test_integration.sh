#!/bin/bash

# Test script for video token server integration
# This script tests the token server endpoints

echo "======================================"
echo "Video Token Server Integration Test"
echo "======================================"
echo ""

# Configuration
SERVER_URL=${1:-"http://localhost:3000"}
API_KEY=${2:-""}

echo "Testing server at: $SERVER_URL"
if [ -n "$API_KEY" ]; then
    echo "Using API key: ${API_KEY:0:10}..."
fi
echo ""

# Test 1: Health Check
echo "Test 1: Health Check"
echo "-------------------"
HEALTH_RESPONSE=$(curl -s "$SERVER_URL/health")
if echo "$HEALTH_RESPONSE" | grep -q "ok"; then
    echo "✅ Health check PASSED"
    echo "Response: $HEALTH_RESPONSE"
else
    echo "❌ Health check FAILED"
    echo "Response: $HEALTH_RESPONSE"
    echo ""
    echo "Is the token server running?"
    echo "Start it with: cd video_token_server && npm start"
    exit 1
fi
echo ""

# Test 2: Token Generation (without API key)
echo "Test 2: Token Generation"
echo "------------------------"

if [ -n "$API_KEY" ]; then
    TOKEN_RESPONSE=$(curl -s -X POST "$SERVER_URL/token" \
        -H "Content-Type: application/json" \
        -H "x-api-key: $API_KEY" \
        -d '{"channel":"test-channel-123","uid":12345}')
else
    TOKEN_RESPONSE=$(curl -s -X POST "$SERVER_URL/token" \
        -H "Content-Type: application/json" \
        -d '{"channel":"test-channel-123","uid":12345}')
fi

if echo "$TOKEN_RESPONSE" | grep -q "token"; then
    echo "✅ Token generation PASSED"
    echo "Channel: test-channel-123"
    echo "UID: 12345"
    
    # Parse and display token info
    APP_ID=$(echo "$TOKEN_RESPONSE" | grep -o '"appId":"[^"]*"' | cut -d'"' -f4)
    TOKEN=$(echo "$TOKEN_RESPONSE" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    EXPIRES=$(echo "$TOKEN_RESPONSE" | grep -o '"expiresAt":"[^"]*"' | cut -d'"' -f4)
    
    echo "App ID: $APP_ID"
    echo "Token: ${TOKEN:0:20}..."
    echo "Expires At: $EXPIRES"
else
    echo "❌ Token generation FAILED"
    echo "Response: $TOKEN_RESPONSE"
    
    if echo "$TOKEN_RESPONSE" | grep -q "Unauthorized"; then
        echo ""
        echo "Hint: Server requires API key. Run with:"
        echo "$0 $SERVER_URL your_api_key"
    fi
fi
echo ""

# Test 3: Error handling - Invalid channel
echo "Test 3: Error Handling (Invalid Channel)"
echo "-----------------------------------------"

if [ -n "$API_KEY" ]; then
    ERROR_RESPONSE=$(curl -s -X POST "$SERVER_URL/token" \
        -H "Content-Type: application/json" \
        -H "x-api-key: $API_KEY" \
        -d '{"channel":"","uid":12345}')
else
    ERROR_RESPONSE=$(curl -s -X POST "$SERVER_URL/token" \
        -H "Content-Type: application/json" \
        -d '{"channel":"","uid":12345}')
fi

if echo "$ERROR_RESPONSE" | grep -q "error"; then
    echo "✅ Error handling PASSED"
    echo "Server correctly rejected empty channel name"
    echo "Response: $ERROR_RESPONSE"
else
    echo "⚠️  Error handling WARNING"
    echo "Server should have rejected empty channel name"
    echo "Response: $ERROR_RESPONSE"
fi
echo ""

# Summary
echo "======================================"
echo "Test Summary"
echo "======================================"
echo "Server URL: $SERVER_URL"
echo ""
echo "All basic tests completed!"
echo ""
echo "Next Steps:"
echo "1. Run the Flutter app: cd shecare_app && flutter run"
echo "2. Navigate to Consultation section"
echo "3. Try starting a video call"
echo ""
echo "For Android emulator, configure app to use: http://10.0.2.2:3000"
echo "For iOS simulator, configure app to use: http://localhost:3000"
echo "Edit: shecare_app/lib/services/app_config.dart"
echo ""
