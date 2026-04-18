import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class AppConfig {
  /// Determines the correct local URL based on the platform
  static String get tokenServerUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  /// The optional API key to access your Node server.
  static const String tokenServerApiKey =
      'Aargod891@shecare'; // Keep whatever you had here!

  /// Holds the Agora App ID dynamically fetched from the token server
  static String? agoraAppId;
}
