import 'package:flutter_test/flutter_test.dart';
import 'package:shecare_app/features/profile/user_profile.dart';

void main() {
  group('UserProfileValidation', () {
    test('validateDisplayName requires non-empty by default', () {
      expect(UserProfileValidation.validateDisplayName(''), isNotNull);
      expect(UserProfileValidation.validateDisplayName('  '), isNotNull);
    });

    test('validateDisplayName enforces length and characters', () {
      expect(UserProfileValidation.validateDisplayName('A'), isNotNull);
      expect(UserProfileValidation.validateDisplayName('Anna'), isNull);
      expect(UserProfileValidation.validateDisplayName("O'Connor"), isNull);
      expect(UserProfileValidation.validateDisplayName('Anna- Marie'), isNull);
      expect(UserProfileValidation.validateDisplayName('Anna123'), isNotNull);
    });

    test('validateEmail allows empty when optional', () {
      expect(UserProfileValidation.validateEmail(''), isNull);
      expect(UserProfileValidation.validateEmail('   '), isNull);
    });

    test('validateEmail rejects invalid emails', () {
      expect(UserProfileValidation.validateEmail('not-an-email'), isNotNull);
      expect(UserProfileValidation.validateEmail('a@b'), isNotNull);
      expect(UserProfileValidation.validateEmail('a@b.'), isNotNull);
    });

    test('validateEmail accepts basic valid emails', () {
      expect(UserProfileValidation.validateEmail('user@example.com'), isNull);
      expect(UserProfileValidation.validateEmail('user.name+tag@example.co.in'), isNull);
    });

    test('validateDateOfBirth enforces minimum age', () {
      final now = DateTime.now();
      final tooYoung = DateTime(now.year - 10, now.month, now.day);
      final okAge = DateTime(now.year - 20, now.month, now.day);

      expect(UserProfileValidation.validateDateOfBirth(null), isNotNull);
      expect(UserProfileValidation.validateDateOfBirth(tooYoung, minimumAgeYears: 13), isNotNull);
      expect(UserProfileValidation.validateDateOfBirth(okAge, minimumAgeYears: 13), isNull);
    });
  });
}
