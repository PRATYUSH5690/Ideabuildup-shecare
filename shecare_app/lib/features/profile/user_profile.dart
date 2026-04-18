import 'dart:convert';

class UserProfile {
  final String? displayName;
  final String? email;
  final DateTime? dateOfBirth;

  const UserProfile({
    this.displayName,
    this.email,
    this.dateOfBirth,
  });

  UserProfile copyWith({
    String? displayName,
    String? email,
    DateTime? dateOfBirth,
    bool clearDisplayName = false,
    bool clearEmail = false,
    bool clearDateOfBirth = false,
  }) {
    return UserProfile(
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      email: clearEmail ? null : (email ?? this.email),
      dateOfBirth: clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
    );
  }

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'email': email,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final dobRaw = json['dateOfBirth'];
    DateTime? dob;
    if (dobRaw is String && dobRaw.isNotEmpty) {
      dob = DateTime.tryParse(dobRaw);
    }

    return UserProfile(
      displayName: (json['displayName'] as String?)?.trim().isEmpty == true
          ? null
          : (json['displayName'] as String?)?.trim(),
      email:
          (json['email'] as String?)?.trim().isEmpty == true ? null : (json['email'] as String?)?.trim(),
      dateOfBirth: dob,
    );
  }

  static UserProfile? tryDecode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static String encode(UserProfile profile) => jsonEncode(profile.toJson());
}

class UserProfileValidation {
  static final RegExp _nameAllowed = RegExp(r"^[a-zA-Z][a-zA-Z\s\-']*$");

  static String? validateDisplayName(String? value, {bool required = true}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return required ? 'Please enter your name' : null;
    if (v.length < 2) return 'Name is too short';
    if (v.length > 50) return 'Name is too long';
    if (!_nameAllowed.hasMatch(v)) return 'Name contains invalid characters';
    return null;
  }

  static String? validateEmail(String? value, {bool required = false}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return required ? 'Please enter your email' : null;

    // Pragmatic email validation: good UX, avoids over-restricting.
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(v)) return 'Please enter a valid email';

    return null;
  }

  static String? validateDateOfBirth(DateTime? dob, {int minimumAgeYears = 13}) {
    if (dob == null) return 'Please select your date of birth';

    final now = DateTime.now();
    if (dob.isAfter(DateTime(now.year, now.month, now.day))) {
      return 'Date of birth can\'t be in the future';
    }

    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }

    if (age < minimumAgeYears) {
      return 'SheCare is designed for users aged $minimumAgeYears+';
    }

    return null;
  }
}
