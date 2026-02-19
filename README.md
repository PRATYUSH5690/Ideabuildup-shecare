# SHE_CARE

A climate-based period tracking and healthcare application for women with integrated video consultation.

## Overview

SheCare is a comprehensive women's health application that provides:
- 🩺 Period tracking with climate-based insights
- 📰 Healthcare updates and articles
- 💬 Chat support
- **🎥 Video consultation with healthcare professionals** (NEW!)
- 📊 Health data tracking and visualization

## Features

### Video Consultation
SheCare now includes real-time video consultation powered by Agora RTC, allowing users to:
- Connect with doctors via secure video calls
- Share health data during consultations
- Experience end-to-end encrypted communication
- Access consultations from anywhere

### Architecture

```
┌─────────────────┐      ┌──────────────────┐      ┌─────────────┐
│  Flutter App    │ ───> │ Token Server     │ ───> │   Agora     │
│  (shecare_app)  │      │ (video_token_    │      │   Platform  │
│                 │      │  server)         │      │             │
└─────────────────┘      └──────────────────┘      └─────────────┘
```

## Project Structure

```
SHE_CARE/
├── shecare_app/              # Flutter mobile application
│   ├── lib/
│   │   ├── consult.dart      # Video consultation UI (Agora integrated)
│   │   ├── services/         # Business logic services
│   │   │   ├── video_token_service.dart  # Token fetching
│   │   │   └── app_config.dart           # Configuration
│   │   ├── main.dart
│   │   └── ... (other screens)
│   ├── INTEGRATION_GUIDE.md  # Detailed integration documentation
│   ├── QUICKSTART.md         # Quick setup guide
│   └── pubspec.yaml
│
├── video_token_server/       # Node.js token generation server
│   ├── server.js             # Express server with Agora token generation
│   ├── package.json
│   ├── Dockerfile            # Docker support
│   └── README.md             # Server-specific documentation
│
└── test_integration.sh       # Integration test script

```

## Quick Start

### Prerequisites
- Flutter 3.x+
- Node.js 14+
- Agora account ([Sign up here](https://console.agora.io/))

### 1. Set Up Video Token Server

```bash
cd video_token_server
npm install
cp .env.example .env
# Edit .env with your Agora credentials
npm start
```

### 2. Set Up Flutter App

```bash
cd shecare_app
flutter pub get

# Configure token server URL in lib/services/app_config.dart
# Then run the app
flutter run
```

### 3. Test Integration

```bash
# From project root
./test_integration.sh
```

For detailed setup instructions, see:
- [Flutter App Quick Start](shecare_app/QUICKSTART.md)
- [Integration Guide](shecare_app/INTEGRATION_GUIDE.md)
- [Token Server Documentation](video_token_server/README.md)

## Video Consultation Flow

1. **User selects a doctor** from the specialists list
2. **Consent dialog** appears for health data sharing
3. **Token is fetched** from the video_token_server
4. **Agora session starts** with secure token
5. **Video call begins** - user can see doctor and vice versa
6. **Controls available**: mute/unmute, camera on/off, end call

## Technology Stack

### Flutter App
- **Flutter**: Mobile UI framework
- **Agora RTC SDK**: Real-time video communication
- **HTTP**: API communication
- **Permission Handler**: Camera/microphone permissions

### Token Server
- **Node.js + Express**: REST API server
- **Agora Token Builder**: Secure token generation
- **Docker**: Containerized deployment

## Configuration

### Token Server (.env)
```env
AGORA_APP_ID=your_app_id
AGORA_APP_CERT=your_certificate
OPTIONAL_ADMIN_API_KEY=your_secret_key
PORT=3000
```

### Flutter App (app_config.dart)
```dart
static const String tokenServerUrl = 'http://10.0.2.2:3000';  // Android
static const String? tokenServerApiKey = null;  // Optional
```

## Security

- ✅ Tokens expire after 24 hours
- ✅ Optional API key authentication
- ✅ End-to-end encrypted video calls
- ✅ Permission-based camera/microphone access
- ✅ No credentials stored in client app

## Development

### Running Locally

**Terminal 1 - Token Server:**
```bash
cd video_token_server
npm start
```

**Terminal 2 - Flutter App:**
```bash
cd shecare_app
flutter run
```

### Testing

Test the integration:
```bash
./test_integration.sh http://localhost:3000
```

### Building for Production

**Token Server:**
```bash
cd video_token_server
docker build -t shecare-token-server .
docker run -p 3000:3000 --env-file .env shecare-token-server
```

**Flutter App:**
```bash
cd shecare_app
flutter build apk  # Android
flutter build ios  # iOS
```

## Deployment

### Token Server
- Deploy to Heroku, AWS, Google Cloud, or any Node.js hosting
- Ensure environment variables are configured
- Use HTTPS in production

### Flutter App
- Update `app_config.dart` with production server URL
- Build release APK/IPA
- Deploy to Play Store / App Store

## Troubleshooting

### Common Issues

**"Cannot connect to token server"**
- Ensure server is running
- Check URL in `app_config.dart`
- For Android emulator, use `10.0.2.2` not `localhost`

**"Unauthorized: Invalid API key"**
- Match API key in server `.env` and app `app_config.dart`
- Or disable API key for testing

**"Video not showing"**
- Grant camera/microphone permissions
- Check Agora credentials in server `.env`
- Verify minimum SDK versions (Android 21+, iOS 11+)

See [INTEGRATION_GUIDE.md](shecare_app/INTEGRATION_GUIDE.md) for detailed troubleshooting.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

MIT

## Support

For issues or questions:
- Check documentation in `shecare_app/INTEGRATION_GUIDE.md`
- Review token server logs
- Verify Agora console for errors
- Test with `./test_integration.sh`

---

**Built with ❤️ for women's healthcare**
