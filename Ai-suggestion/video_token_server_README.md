# SheCare Video Token Server

A secure, minimal Node.js server for generating Agora RTC tokens for video consultations in the SheCare app.

## Overview

This server provides a single endpoint that generates short-lived authentication tokens for Agora video calls. It's designed to be simple, secure, and easy to deploy.

## Features

- 🔒 Secure token generation with 24-hour expiration
- 🔑 Optional API key authentication
- 🚀 Minimal dependencies (Express + Agora SDK)
- 🐳 Docker support for easy deployment
- ⚡ CORS enabled for cross-origin requests
- 💚 Health check endpoint for monitoring

## Prerequisites

- Node.js 14+ 
- An Agora account with App ID and Certificate ([Get one here](https://console.agora.io/))

## Installation

1. Navigate to the server directory:
```bash
cd video_token_server
```

2. Install dependencies:
```bash
npm install
```

3. Create a `.env` file from the template:
```bash
cp .env.example .env
```

4. Edit `.env` and add your Agora credentials:
```env
AGORA_APP_ID=your_actual_app_id
AGORA_APP_CERT=your_actual_certificate
OPTIONAL_ADMIN_API_KEY=your_secret_key  # Optional but recommended
PORT=3000
```

## Usage

### Start the Server

```bash
npm start
```

The server will start on `http://localhost:3000` (or your configured PORT).

### API Endpoints

#### Health Check
```http
GET /health
```

**Response:**
```json
{
  "status": "ok",
  "timestamp": "2026-02-19T09:08:51.025Z"
}
```

#### Generate Token
```http
POST /token
Content-Type: application/json
x-api-key: your_secret_key  (if OPTIONAL_ADMIN_API_KEY is set)

{
  "channel": "consultation-room-123",
  "uid": 12345
}
```

**Request Body:**
- `channel` (required): Channel name as a string
- `uid` (optional): User ID as a number. If omitted, defaults to 0 (Agora auto-assigns)

**Response (Success - 200):**
```json
{
  "token": "006abc...",
  "appId": "your_app_id",
  "channel": "consultation-room-123",
  "uid": 12345,
  "expiresAt": "2026-02-20T09:08:51.025Z"
}
```

**Response (Error - 400):**
```json
{
  "error": "Invalid or missing channel name"
}
```

**Response (Error - 401):**
```json
{
  "error": "Unauthorized: Invalid or missing API key"
}
```

#### Validate Profile (Backend Validation)
```http
POST /api/profile/validate
Content-Type: application/json
x-api-key: your_secret_key  (if OPTIONAL_ADMIN_API_KEY is set)

{
  "displayName": "Asha Sharma",
  "email": "asha@example.com",
  "dateOfBirth": "2001-04-18T00:00:00.000Z"
}
```

**Rules (same intent as Flutter validators):**
- `displayName` required, 2–50 chars, letters/spaces/`-`/`'` only
- `email` optional, must look like an email if present
- `dateOfBirth` required, cannot be future, must be age 13+

**Response (Success - 200):**
```json
{
  "isValid": true,
  "normalized": {
    "displayName": "Asha Sharma",
    "email": "asha@example.com",
    "dateOfBirth": "2001-04-18T00:00:00.000Z"
  }
}
```

**Response (Validation Error - 400):**
```json
{
  "isValid": false,
  "errors": {
    "displayName": "Please enter your name",
    "dateOfBirth": "SheCare is designed for users aged 13+"
  }
}
```

### Using from Flutter (consult.dart)

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<Map<String, dynamic>> getAgoraToken(String channelName, int uid) async {
  final response = await http.post(
    Uri.parse('http://localhost:3000/token'),
    headers: {
      'Content-Type': 'application/json',
      'x-api-key': 'your_secret_key', // If API key is configured
    },
    body: jsonEncode({
      'channel': channelName,
      'uid': uid,
    }),
  );
  
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to get token: ${response.body}');
  }
}
```

## Docker Deployment

### Build and Run with Docker

```bash
docker build -t shecare-token-server .
docker run -p 3000:3000 --env-file .env shecare-token-server
```

### Using Docker Compose

```bash
docker-compose up -d
```

This will start the server in the background. View logs with:
```bash
docker-compose logs -f
```

## Security Considerations

1. **API Key**: Always set `OPTIONAL_ADMIN_API_KEY` in production to prevent unauthorized token generation
2. **HTTPS**: Deploy behind a reverse proxy (nginx, Caddy) with SSL/TLS in production
3. **Rate Limiting**: Consider adding rate limiting middleware for production use
4. **Environment Variables**: Never commit `.env` file to version control
5. **Token Expiration**: Tokens expire after 24 hours. Adjust in `server.js` if needed

## Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `AGORA_APP_ID` | Yes | Your Agora App ID |
| `AGORA_APP_CERT` | Yes | Your Agora App Certificate |
| `OPTIONAL_ADMIN_API_KEY` | No | API key for securing the /token endpoint |
| `PORT` | No | Server port (default: 3000) |

## Troubleshooting

**Server won't start:**
- Ensure Node.js 14+ is installed
- Check that `.env` file exists and contains valid values
- Verify port 3000 is not already in use

**401 Unauthorized:**
- Verify the `x-api-key` header matches `OPTIONAL_ADMIN_API_KEY`
- If you don't want API key auth, remove/unset `OPTIONAL_ADMIN_API_KEY`

**Token generation fails:**
- Confirm `AGORA_APP_ID` and `AGORA_APP_CERT` are correct
- Check server logs for detailed error messages

## License

MIT
