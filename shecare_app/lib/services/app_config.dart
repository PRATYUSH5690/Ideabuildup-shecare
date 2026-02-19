class AppConfig {
  // Video Token Server Configuration
  // Update this to match your deployed server URL
  // Examples:
  //   - Local Android Emulator: 'http://10.0.2.2:3000'
  //   - Local iOS Simulator: 'http://localhost:3000'
  //   - Production: 'https://your-server.com'
  static const String tokenServerUrl = 'http://10.0.2.2:3000';
  
  // Optional: API Key for token server authentication
  // Set this if your server has OPTIONAL_ADMIN_API_KEY configured
  static const String? tokenServerApiKey = null;
  
  // Agora Configuration (populated from token server response)
  // These are returned by the token server and don't need to be configured here
  static String? agoraAppId;
}
