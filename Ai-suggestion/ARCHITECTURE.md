# Video Consultation Architecture

This document explains the technical architecture of the video consultation feature in SheCare.

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         User's Device                            │
│                                                                   │
│  ┌────────────────────────────────────────────────────────┐    │
│  │          SheCare Flutter App (shecare_app)             │    │
│  │                                                         │    │
│  │  ┌─────────────────────────────────────────────────┐  │    │
│  │  │       VideoConsultationScreen                   │  │    │
│  │  │  - Manages Agora RTC Engine                     │  │    │
│  │  │  - Renders video (local & remote)               │  │    │
│  │  │  - Controls (mute, camera, end call)            │  │    │
│  │  └─────────────────┬───────────────────────────────┘  │    │
│  │                    │                                    │    │
│  │  ┌─────────────────▼───────────────────────────────┐  │    │
│  │  │       VideoTokenService                         │  │    │
│  │  │  - Fetches tokens from server                   │  │    │
│  │  │  - Handles errors & timeouts                    │  │    │
│  │  └─────────────────┬───────────────────────────────┘  │    │
│  │                    │ HTTP POST /token                  │    │
│  └────────────────────┼───────────────────────────────────┘    │
└─────────────────────────┼─────────────────────────────────────┘
                          │
                          │ HTTPS (Production)
                          │ HTTP (Development)
                          │
┌─────────────────────────▼─────────────────────────────────────┐
│                    Token Server                                │
│                (video_token_server)                            │
│                                                                 │
│  ┌──────────────────────────────────────────────────────┐    │
│  │              Express.js Server                       │    │
│  │                                                       │    │
│  │  POST /token                                          │    │
│  │  ├─ Validates channel name & UID                      │    │
│  │  ├─ Checks API key (if configured)                    │    │
│  │  ├─ Generates Agora RTC token                         │    │
│  │  └─ Returns: token, appId, channel, uid, expiresAt   │    │
│  │                                                       │    │
│  │  GET /health                                          │    │
│  │  └─ Returns: status, timestamp                        │    │
│  │                                                       │    │
│  └───────────────────┬───────────────────────────────────┘    │
│                      │ Uses                                    │
│  ┌───────────────────▼───────────────────────────────────┐    │
│  │         Agora Token Builder SDK                       │    │
│  │  - buildTokenWithUid()                                │    │
│  │  - Uses App ID + Certificate                          │    │
│  │  - Generates 24-hour tokens                           │    │
│  └───────────────────────────────────────────────────────┘    │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          │ Token contains auth info
                          │
┌─────────────────────────▼─────────────────────────────────────┐
│                    Agora RTC Platform                          │
│                   (Cloud Infrastructure)                        │
│                                                                 │
│  - Receives connection requests with tokens                    │
│  - Validates tokens                                            │
│  - Routes video/audio streams between users                    │
│  - Manages channel lifecycles                                  │
│  - Provides real-time communication infrastructure             │
│                                                                 │
└─────────────────────────────────────────────────────────────┘
```

## Sequence Diagram: Video Consultation Flow

```
User          Flutter App       Token Service      Token Server      Agora Platform
  │                │                  │                  │                  │
  │  Tap Consult   │                  │                  │                  │
  ├───────────────>│                  │                  │                  │
  │                │                  │                  │                  │
  │                │ Request Permissions                 │                  │
  │                ├─────────────────>│                  │                  │
  │ <Allow Camera/Mic>                │                  │                  │
  │                │                  │                  │                  │
  │                │  getToken()      │                  │                  │
  │                ├─────────────────>│                  │                  │
  │                │                  │  POST /token     │                  │
  │                │                  ├─────────────────>│                  │
  │                │                  │                  │                  │
  │                │                  │  Validate params │                  │
  │                │                  │  Generate token  │                  │
  │                │                  │  <using Agora SDK>                  │
  │                │                  │                  │                  │
  │                │                  │  Return token    │                  │
  │                │                  │<─────────────────┤                  │
  │                │  Token data      │                  │                  │
  │                │<─────────────────┤                  │                  │
  │                │                  │                  │                  │
  │                │ Initialize Agora │                  │                  │
  │                │ RTC Engine       │                  │                  │
  │                ├──────────────────────────────────────────────────────>│
  │                │                  │                  │  Validate Token  │
  │                │                  │                  │                  │
  │                │ Join Channel with token             │                  │
  │                ├──────────────────────────────────────────────────────>│
  │                │                  │                  │  Create/Join     │
  │                │                  │                  │  Channel         │
  │                │                  │                  │                  │
  │                │ <──────── Channel Joined ──────────────────────────────┤
  │                │                  │                  │                  │
  │  Video Stream  │                  │                  │                  │
  │  Starts        │                  │                  │                  │
  │<───────────────┤                  │                  │                  │
  │                │                  │                  │                  │
  │  [Doctor joins same channel]     │                  │                  │
  │                │                  │                  │                  │
  │                │ <──────── User Joined Event ────────────────────────────┤
  │                │                  │                  │                  │
  │  Video Call    │<═══════════ Video/Audio Streams ═══════════════════════>│
  │  In Progress   │                  │                  │                  │
  │                │                  │                  │                  │
  │  End Call      │                  │                  │                  │
  ├───────────────>│                  │                  │                  │
  │                │ Leave Channel    │                  │                  │
  │                ├──────────────────────────────────────────────────────>│
  │                │                  │                  │                  │
  │                │ Release Engine   │                  │                  │
  │                ├──────────────────────────────────────────────────────>│
  │                │                  │                  │                  │
  │  Return to     │                  │                  │                  │
  │  Doctor List   │                  │                  │                  │
  │<───────────────┤                  │                  │                  │
```

## Component Breakdown

### 1. Flutter App (Client)

**Location**: `shecare_app/lib/`

**Key Components**:

- **consult.dart**
  - `VideoConsultationScreen`: Stateful widget managing video call UI
  - Lifecycle: initState → fetch token → join channel → dispose

- **services/video_token_service.dart**
  - Static methods for HTTP communication
  - `getToken()`: Fetches token from server
  - `checkHealth()`: Verifies server availability

- **services/app_config.dart**
  - Configuration constants
  - Server URL, API key

**Dependencies**:
- `agora_rtc_engine: ^6.3.2` - Video SDK
- `http: ^1.1.0` - Network requests
- `permission_handler: ^11.0.1` - Permissions

### 2. Token Server (Backend)

**Location**: `video_token_server/`

**Key Components**:

- **server.js**
  - Express.js REST API
  - Two endpoints: `/health` and `/token`
  - Token generation using Agora SDK
  - Environment-based configuration

**Dependencies**:
- `express: ^4.18.2` - Web framework
- `agora-token: ^2.0.3` - Token generation
- `dotenv: ^16.3.1` - Environment config
- `cors: ^2.8.5` - CORS support

**Environment Variables**:
```
AGORA_APP_ID       - Required
AGORA_APP_CERT     - Required
OPTIONAL_ADMIN_API_KEY - Optional
PORT               - Optional (default: 3000)
```

### 3. Agora Platform (External Service)

**Provider**: Agora.io

**Services Used**:
- RTC (Real-Time Communication)
- Token authentication
- Video/audio routing
- Channel management

**Not Included in Repository**:
- Runs in Agora's cloud
- Requires account and credentials
- Billed based on usage

## Data Flow

### Token Request Flow

1. **User Action**: User taps "Consult" button
2. **Permission Request**: App requests camera/microphone permissions
3. **Token Request**: 
   ```dart
   VideoTokenService.getToken(
     channelName: "consultation-1234567890",
     uid: 12345
   )
   ```
4. **HTTP Request**:
   ```http
   POST http://10.0.2.2:3000/token
   Content-Type: application/json
   
   {
     "channel": "consultation-1234567890",
     "uid": 12345
   }
   ```
5. **Server Processing**:
   - Validate channel name (not empty)
   - Validate UID (non-negative integer)
   - Generate token using Agora SDK
   - Calculate expiration (current time + 24 hours)
6. **Response**:
   ```json
   {
     "token": "006abc123...",
     "appId": "your_app_id",
     "channel": "consultation-1234567890",
     "uid": 12345,
     "expiresAt": "2026-02-20T09:23:00.000Z"
   }
   ```
7. **App Processing**:
   - Store App ID
   - Use token to join channel

### Video Stream Flow

1. **Initialization**:
   ```dart
   _engine = createAgoraRtcEngine();
   await _engine.initialize(RtcEngineContext(
     appId: tokenData['appId'],
   ));
   ```

2. **Join Channel**:
   ```dart
   await _engine.joinChannel(
     token: tokenData['token'],
     channelId: tokenData['channel'],
     uid: tokenData['uid'],
   );
   ```

3. **Video Rendering**:
   - **Local Video**: `AgoraVideoView` with uid: 0
   - **Remote Video**: `AgoraVideoView` with uid: remoteUid

4. **Events**:
   - `onJoinChannelSuccess`: User successfully joined
   - `onUserJoined`: Remote user joined
   - `onUserOffline`: Remote user left
   - `onError`: Error occurred

## Security Architecture

### Token Security

1. **Token Generation** (Server-side only)
   - Requires App ID + Certificate (secret)
   - Certificate never sent to client
   - Tokens expire after 24 hours

2. **API Key Authentication** (Optional)
   - Server checks `x-api-key` header
   - Prevents unauthorized token generation
   - Recommended for production

3. **HTTPS/TLS** (Production)
   - Encrypt token transmission
   - Prevent man-in-the-middle attacks

### Permission Security

1. **Runtime Permissions**
   - Request only when needed
   - User can deny at any time
   - App handles denial gracefully

2. **Platform Permissions**
   - Android: Declared in AndroidManifest.xml
   - iOS: Declared in Info.plist with descriptions

## Scalability Considerations

### Current Architecture
- **Stateless Server**: No session storage
- **Horizontal Scaling**: Can run multiple server instances
- **Load Balancing**: Use nginx/HAProxy for multiple servers

### Agora Platform
- Automatically handles scaling
- Supports millions of concurrent users
- Global edge network

### Future Enhancements
- **Database**: Store consultation history
- **Authentication**: User login/JWT
- **Redis**: Token caching
- **Message Queue**: Async processing

## Error Handling

### Client-Side Errors

1. **Network Errors**
   - Timeout (10s for token fetch)
   - No internet connection
   - Server unreachable

2. **Permission Errors**
   - Camera denied
   - Microphone denied

3. **Agora Errors**
   - Join channel failed
   - Connection lost
   - Invalid token

### Server-Side Errors

1. **Validation Errors**
   - Empty channel name → 400
   - Invalid UID → 400

2. **Authentication Errors**
   - Missing API key → 401
   - Invalid API key → 401

3. **Generation Errors**
   - Invalid App ID/Certificate → 500

## Performance Optimization

### Flutter App
- Lazy loading of Agora SDK
- Dispose engine on screen exit
- Minimize rebuilds with setState

### Token Server
- In-memory processing (no DB)
- CORS enabled for browser testing
- Express.js compression (add if needed)

### Network
- Keep-alive connections
- HTTP/2 support (future)
- CDN for static assets (if any)

## Monitoring & Debugging

### Logs to Monitor

**Flutter App**:
```dart
print("Fetching token...");
print("Token received: ${tokenData['token'].substring(0, 20)}...");
print("Joining channel: ${tokenData['channel']}");
```

**Token Server**:
```javascript
console.log(`Token generated for channel: ${channel}, uid: ${userId}`);
console.error('Error generating token:', error);
```

**Agora Console**:
- Real-time usage statistics
- Error rates
- Connection quality metrics

## Testing Strategy

### Unit Tests
- Token service mock responses
- Error handling validation

### Integration Tests
- Token server endpoints
- Health check
- Token generation

### E2E Tests
- Full consultation flow
- Multi-user scenarios
- Permission handling

### Current Test Coverage
- ✅ Integration test script (`test_integration.sh`)
- ⏭️ Unit tests (recommended for production)
- ⏭️ E2E tests (recommended for production)

## Deployment Architecture

### Development
```
Developer Machine
├── Token Server (localhost:3000)
└── Flutter App (emulator/device)
```

### Production
```
                    ┌─────────────────┐
                    │   Load Balancer │
                    └────────┬────────┘
                             │
                    ┌────────┴────────┐
                    │                 │
            ┌───────▼──────┐  ┌───────▼──────┐
            │ Token Server │  │ Token Server │
            │  Instance 1  │  │  Instance 2  │
            └──────────────┘  └──────────────┘
                             │
                    ┌────────▼────────┐
                    │  Agora Platform │
                    └─────────────────┘
                             │
                    ┌────────▼────────┐
                    │  Mobile Devices │
                    └─────────────────┘
```

## References

- [Agora Token Server Documentation](https://docs.agora.io/en/video-calling/develop/authentication-workflow)
- [Agora Flutter SDK](https://docs.agora.io/en/video-calling/get-started/get-started-sdk?platform=flutter)
- [Express.js Best Practices](https://expressjs.com/en/advanced/best-practice-security.html)
- [Flutter Permission Handler](https://pub.dev/packages/permission_handler)

---

**Last Updated**: 2026-02-19
