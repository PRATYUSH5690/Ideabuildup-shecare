import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shecare_app/core/services/app_config.dart';

class VideoTokenService {
  static String get _baseUrl => AppConfig.tokenServerUrl;
  static String? get _apiKey => AppConfig.tokenServerApiKey;
  
  /// Fetches an Agora RTC token from the video token server
  /// 
  /// [channelName] - The channel name for the video call
  /// [uid] - Optional user ID (defaults to 0 for auto-assignment)
  /// 
  /// Returns a Map containing:
  /// - token: The Agora RTC token
  /// - appId: Agora App ID
  /// - channel: Channel name
  /// - uid: User ID
  /// - expiresAt: Token expiration timestamp
  /// 
  /// Throws an exception if the request fails
  static Future<Map<String, dynamic>> getToken({
    required String channelName,
    int uid = 0,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/token');
      
      final headers = {
        'Content-Type': 'application/json',
      };
      
      // Add API key header if configured
      final apiKey = _apiKey;
      if (apiKey != null && apiKey.isNotEmpty) {
        headers['x-api-key'] = apiKey;
      }
      
      final body = jsonEncode({
        'channel': channelName,
        'uid': uid,
      });
      
      final response = await http.post(
        url,
        headers: headers,
        body: body,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - Please check if the token server is running');
        },
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid or missing API key');
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception('Bad request: ${error['error'] ?? 'Invalid parameters'}');
      } else {
        throw Exception('Failed to get token: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      if (e.toString().contains('Failed host lookup') || 
          e.toString().contains('SocketException')) {
        throw Exception('Network error: Cannot connect to token server. Please check if the server is running at $_baseUrl');
      }
      rethrow;
    }
  }
  
  /// Checks if the token server is healthy and responding
  static Future<bool> checkHealth() async {
    try {
      final url = Uri.parse('$_baseUrl/health');
      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'ok';
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
