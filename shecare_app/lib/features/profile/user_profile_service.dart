import 'package:shared_preferences/shared_preferences.dart';

import 'user_profile.dart';

class UserProfileService {
  static const _prefKey = 'user_profile_v1';

  static Future<UserProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return UserProfile.tryDecode(prefs.getString(_prefKey));
  }

  static Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, UserProfile.encode(profile));
  }

  static Future<UserProfile> update({
    String? displayName,
    String? email,
    DateTime? dateOfBirth,
  }) async {
    final existing = await load() ?? const UserProfile();
    final updated = existing.copyWith(
      displayName: displayName,
      email: email,
      dateOfBirth: dateOfBirth,
    );
    await save(updated);
    return updated;
  }
}
