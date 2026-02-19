# Quick Start Guide for Video Consultation

This guide will help you quickly test the video consultation integration.

## Prerequisites

1. **Agora Account** - Sign up at https://console.agora.io/
2. **Node.js** - For running the token server
3. **Flutter** - For running the mobile app

## Step 1: Set Up Token Server

```bash
# Navigate to token server directory
cd video_token_server

# Install dependencies
npm install

# Create .env file
cp .env.example .env

# Edit .env and add your Agora credentials
# Get these from https://console.agora.io/
nano .env  # or use your preferred editor
```

Your `.env` file should look like:
```env
AGORA_APP_ID=your_actual_app_id_here
AGORA_APP_CERT=your_actual_certificate_here
OPTIONAL_ADMIN_API_KEY=my_secret_key_123  # Optional
PORT=3000
```

```bash
# Start the server
npm start

# You should see:
# Agora Token Server running on port 3000
# API Key authentication: ENABLED (or DISABLED)
```

## Step 2: Test Token Server

In a new terminal, test the server is working:

```bash
# Health check
curl http://localhost:3000/health

# Expected response:
# {"status":"ok","timestamp":"2026-02-19T..."}

# Generate a test token
curl -X POST http://localhost:3000/token \
  -H "Content-Type: application/json" \
  -H "x-api-key: my_secret_key_123" \
  -d '{"channel":"test-channel","uid":12345}'

# Expected response:
# {
#   "token": "006abc123...",
#   "appId": "your_app_id",
#   "channel": "test-channel",
#   "uid": 12345,
#   "expiresAt": "2026-02-20T..."
# }
```

If you get a token back, the server is working! ✅

## Step 3: Configure Flutter App

```bash
# Navigate to Flutter app directory
cd ../shecare_app

# Install dependencies
flutter pub get
```

Edit `lib/services/app_config.dart`:

**For Android Emulator:**
```dart
static const String tokenServerUrl = 'http://10.0.2.2:3000';
```

**For iOS Simulator:**
```dart
static const String tokenServerUrl = 'http://localhost:3000';
```

**For Physical Device (same network):**
```dart
static const String tokenServerUrl = 'http://YOUR_COMPUTER_IP:3000';
// Example: 'http://192.168.1.100:3000'
```

If you set an API key in the server, also update:
```dart
static const String? tokenServerApiKey = 'my_secret_key_123';
```

## Step 4: Run the App

```bash
# Make sure token server is still running in another terminal!

# For Android
flutter run

# For iOS
flutter run

# For specific device
flutter devices  # List available devices
flutter run -d <device_id>
```

## Step 5: Test Video Consultation

1. **Navigate to Consultation**
   - Open the app
   - Tap on "Specialists" or navigate to the consultation panel
   - Select any doctor
   - Tap "Info"
   - Tap "Consult"
   - Accept the data sharing consent

2. **Grant Permissions**
   - When prompted, allow Camera access
   - Allow Microphone access

3. **Verify Connection**
   - You should see:
     - Loading indicator with "Initializing..." message
     - "Fetching token..." status
     - "Initializing video engine..." status
     - "Joining consultation..." status
     - "Connected - Waiting for doctor..." when successful
   - Your local camera preview should appear in bottom-right corner
   - Status indicator at top-right should show "Connected"

4. **Test Controls**
   - Tap microphone button to mute/unmute
   - Tap camera button to turn camera on/off
   - Tap red phone button to end call

## Troubleshooting

### "Network error: Cannot connect to token server"

**On Android Emulator:**
- Make sure you're using `http://10.0.2.2:3000` (not `localhost`)
- Check token server is running: `curl http://localhost:3000/health`

**On iOS Simulator:**
- Use `http://localhost:3000` or `http://127.0.0.1:3000`

**On Physical Device:**
- Ensure device and computer are on same WiFi network
- Use your computer's IP address: `http://192.168.1.X:3000`
- Find your IP:
  - Mac/Linux: `ifconfig | grep inet`
  - Windows: `ipconfig`

### "Unauthorized: Invalid or missing API key"

- Check if server has `OPTIONAL_ADMIN_API_KEY` set in `.env`
- Update `app_config.dart` to match the API key
- Or remove `OPTIONAL_ADMIN_API_KEY` from server `.env` for testing

### "Error generating token"

- Verify `AGORA_APP_ID` and `AGORA_APP_CERT` in server `.env`
- Check they're correct in Agora console
- Ensure no extra spaces or quotes in `.env` file

### App crashes on joining call

- Check Android minSdk is 21+ in `build.gradle.kts`
- Verify iOS deployment target is 11.0+ in `Podfile`
- Run `flutter clean && flutter pub get`

### Camera/Microphone not working

**Android:**
- Check `AndroidManifest.xml` has camera and microphone permissions
- Manually grant permissions in device settings

**iOS:**
- Check `Info.plist` has usage descriptions
- Manually grant permissions in device settings

## Testing with Two Users

To test actual video calling between two people:

### Option 1: Two Physical Devices

1. Run app on Device 1
2. Run app on Device 2 (using same token server)
3. Both start a consultation
4. They'll be placed in different channels by default

To join the **same** channel for testing:
- Modify `consult.dart` line where `channelName` is generated
- Hard-code to same value: `final channelName = "test-room";`
- Both users will join the same call

### Option 2: Use Agora Web Demo

1. Start consultation in Flutter app
2. Note the channel name from logs
3. Go to https://webdemo.agora.io/
4. Enter your App ID
5. Join the same channel name
6. You should see each other's video

## Monitoring

### Token Server Logs

Watch the server terminal for requests:
```
POST /token - Channel: consultation-1234567890, UID: 12345
Token generated successfully
```

### Flutter App Logs

Watch for connection events:
```
flutter run -v
```

Look for:
- "Requesting permissions..."
- "Fetching token..."
- "Initializing video engine..."
- "Joining consultation..."
- "Connected - Waiting for doctor..."
- "Doctor joined" (when second user joins)

## Next Steps

Once basic testing works:

1. **Production Deployment**
   - Deploy token server to cloud (Heroku, AWS, etc.)
   - Update `app_config.dart` with production URL
   - Use HTTPS in production

2. **Enhanced Features**
   - Implement chat during calls
   - Add screen sharing
   - Implement call recording
   - Add network quality indicators

3. **Security**
   - Always use API key in production
   - Implement rate limiting
   - Add user authentication
   - Use HTTPS for token server

## Support

If you encounter issues:

1. Check server logs for errors
2. Check Flutter logs with `flutter run -v`
3. Verify Agora console for project status
4. Check network connectivity
5. Review INTEGRATION_GUIDE.md for detailed troubleshooting

## Resources

- [Agora Console](https://console.agora.io/)
- [Agora Flutter Quickstart](https://docs.agora.io/en/video-calling/get-started/get-started-sdk?platform=flutter)
- [Token Server README](../video_token_server/README.md)
- [Integration Guide](INTEGRATION_GUIDE.md)

---

**Happy testing! 🎥📱**
