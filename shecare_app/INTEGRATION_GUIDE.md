# Video Consultation Integration Guide

This guide explains how the Flutter app integrates with the video_token_server for real-time video consultations using Agora RTC.

## Overview

The integration connects the SheCare Flutter app with the video token server to enable secure, real-time video consultations between patients and doctors using the Agora platform.

## Architecture

```
Flutter App (consult.dart)
    ↓
VideoTokenService (video_token_service.dart)
    ↓
Token Server (video_token_server)
    ↓
Agora RTC Platform
    ↓
Video Call Session
```

## Components Added

### 1. Dependencies (pubspec.yaml)
- **http**: ^1.1.0 - For making HTTP requests to the token server
- **agora_rtc_engine**: ^6.3.2 - Agora SDK for video calling
- **permission_handler**: ^11.0.1 - For requesting camera/microphone permissions

### 2. Service Layer (lib/services/)

#### app_config.dart
Configuration file for server URLs and API keys:
- `tokenServerUrl`: URL of the video token server
- `tokenServerApiKey`: Optional API key for server authentication
- Default configuration uses `http://10.0.2.2:3000` for Android emulator

#### video_token_service.dart
Service class for interacting with the token server:
- `getToken()`: Fetches an Agora RTC token from the server
- `checkHealth()`: Verifies token server is running
- Includes comprehensive error handling and timeout management

### 3. UI Integration (lib/consult.dart)

#### VideoConsultationScreen
Converted from StatelessWidget to StatefulWidget with full Agora integration:

**Key Features:**
- Automatic token fetching on initialization
- Real-time video rendering (local and remote)
- Camera and microphone controls (mute/unmute, on/off)
- Connection status indicators
- Error handling with user-friendly dialogs
- Proper resource cleanup on exit

**UI Elements:**
- Remote video view (doctor's camera) - full screen
- Local video preview (patient's camera) - bottom-right corner
- Control buttons: Mute/Unmute, Camera On/Off, End Call, Chat
- Status indicators: Encryption badge, Connection status
- Loading states with status messages

## Setup Instructions

### 1. Configure the Token Server

First, ensure the video_token_server is running:

```bash
cd video_token_server
npm install
cp .env.example .env
# Edit .env with your Agora credentials
npm start
```

### 2. Update Flutter Configuration

Edit `lib/services/app_config.dart`:

```dart
// For Android Emulator
static const String tokenServerUrl = 'http://10.0.2.2:3000';

// For iOS Simulator  
static const String tokenServerUrl = 'http://localhost:3000';

// For Production
static const String tokenServerUrl = 'https://your-server.com';

// If your server requires API key
static const String? tokenServerApiKey = 'your_api_key_here';
```

### 3. Install Dependencies

```bash
cd shecare_app
flutter pub get
```

### 4. Platform-Specific Setup

#### Android (android/app/src/main/AndroidManifest.xml)

Add permissions:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

Set minimum SDK version in `android/app/build.gradle`:
```gradle
minSdkVersion 21
```

#### iOS (ios/Runner/Info.plist)

Add permission descriptions:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for video consultations</string>
<key>NSMicrophoneUsageDescription</key>
<string>Microphone access is required for video consultations</string>
```

Set minimum iOS version in `ios/Podfile`:
```ruby
platform :ios, '11.0'
```

### 5. Run the App

```bash
flutter run
```

## How It Works

### Flow of a Video Consultation

1. **User Initiates Consultation**
   - User selects a doctor and clicks "Consult"
   - Consent dialog appears for data sharing
   - User accepts and VideoConsultationScreen is opened

2. **Initialization**
   - App requests camera and microphone permissions
   - Unique channel name is generated (e.g., "consultation-1234567890")
   - User ID is generated from timestamp

3. **Token Fetching**
   - VideoTokenService.getToken() is called
   - POST request sent to token server at `/token`
   - Server generates and returns:
     - Agora RTC token (24-hour validity)
     - App ID
     - Channel name
     - User ID
     - Expiration timestamp

4. **Agora Initialization**
   - Agora RTC engine is initialized with App ID
   - Event handlers are registered for:
     - Join success
     - Remote user joined
     - Remote user left
     - Errors
   - Video is enabled
   - Camera preview starts

5. **Joining Channel**
   - User joins the Agora channel with the token
   - Local video preview appears in bottom-right corner
   - Status changes to "Connected - Waiting for doctor..."

6. **Active Call**
   - When doctor joins, remote video appears full-screen
   - User can:
     - Toggle microphone (mute/unmute)
     - Toggle camera (on/off)
     - End the call
     - (Future: Open chat)

7. **Call End**
   - User clicks "End Call" button
   - Engine leaves the channel
   - Resources are cleaned up
   - Returns to doctor detail screen

## Error Handling

The integration includes comprehensive error handling:

### Network Errors
- **Token server unreachable**: Shows dialog with troubleshooting steps
- **Timeout**: 10-second timeout on token requests
- **Connection lost**: Agora SDK handles reconnection automatically

### Permission Errors
- Camera/microphone permissions are requested before starting
- If denied, error dialog guides user to grant permissions

### Server Errors
- **401 Unauthorized**: Invalid or missing API key
- **400 Bad Request**: Invalid channel name or UID
- **500 Server Error**: Token generation failed

### Agora Errors
- Real-time error reporting through event handlers
- Status messages updated to show connection state
- User-friendly error dialogs with actionable information

## Testing

### Local Testing

1. **Start Token Server**
   ```bash
   cd video_token_server
   npm start
   ```

2. **Run Flutter App**
   ```bash
   cd shecare_app
   flutter run
   ```

3. **Initiate Consultation**
   - Navigate to Specialists → Select Doctor → Info → Consult
   - Accept data sharing consent
   - Video screen should appear with local preview

4. **Verify Token Fetching**
   - Check token server logs for incoming POST /token requests
   - Verify response includes token, appId, channel, uid

### Testing with Multiple Users

To test doctor-patient interaction:

1. Run two instances of the app (or use Agora Web SDK demo)
2. Both should join the same channel (manually set channel name for testing)
3. Both users' videos should appear

## Security Considerations

1. **Token Expiration**: Tokens expire after 24 hours (configurable in server)
2. **API Key Authentication**: Set `tokenServerApiKey` in production
3. **HTTPS**: Use HTTPS for production token server
4. **Permissions**: App only requests permissions when needed
5. **Channel Names**: Unique channel names prevent unauthorized joining

## Troubleshooting

### "Network error: Cannot connect to token server"
- Ensure token server is running
- Check `tokenServerUrl` in app_config.dart
- For Android emulator, use `10.0.2.2` instead of `localhost`
- For iOS simulator, use `localhost` or `127.0.0.1`

### "Unauthorized: Invalid or missing API key"
- Check if server has `OPTIONAL_ADMIN_API_KEY` set
- Update `tokenServerApiKey` in app_config.dart to match

### Video not appearing
- Check camera/microphone permissions are granted
- Verify Agora App ID and Certificate are correct in server .env
- Check Agora console for project status

### Build errors
- Run `flutter pub get` to install dependencies
- Check minimum SDK versions (Android 21+, iOS 11+)
- Clear build cache: `flutter clean && flutter pub get`

## Future Enhancements

Potential improvements for the integration:

1. **Chat Integration**: Implement real-time chat during video calls
2. **Screen Sharing**: Allow doctors to share medical reports
3. **Recording**: Add consultation recording with consent
4. **Network Quality Indicators**: Show connection quality in real-time
5. **Reconnection Logic**: Handle network interruptions gracefully
6. **Virtual Background**: Add background blur for privacy
7. **Picture-in-Picture**: Allow minimized video view
8. **Call History**: Store consultation records
9. **Scheduled Calls**: Book appointments in advance
10. **Multi-party Calls**: Support group consultations

## API Reference

### VideoTokenService

```dart
// Fetch token for video call
final tokenData = await VideoTokenService.getToken(
  channelName: 'consultation-123',
  uid: 12345, // Optional, defaults to 0
);

// Check server health
final isHealthy = await VideoTokenService.checkHealth();
```

### Token Response Format

```json
{
  "token": "006abc123...",
  "appId": "your_agora_app_id",
  "channel": "consultation-123",
  "uid": 12345,
  "expiresAt": "2026-02-20T09:23:00.000Z"
}
```

## Resources

- [Agora Flutter SDK Documentation](https://docs.agora.io/en/video-calling/get-started/get-started-sdk?platform=flutter)
- [Token Server Documentation](../video_token_server/README.md)
- [Agora Console](https://console.agora.io/)
- [Flutter Permission Handler](https://pub.dev/packages/permission_handler)

## Support

For issues or questions:
1. Check token server logs for errors
2. Verify Agora credentials are correct
3. Test network connectivity
4. Review Agora console for usage and errors
5. Check Flutter app logs for detailed error messages
