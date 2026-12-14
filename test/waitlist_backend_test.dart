import 'dart:async';
import 'dart:convert';

import 'package:astromett/core/config/supabase_config.dart';
import 'package:astromett/core/errors/waitlist_exception.dart';
import 'package:astromett/features/waitlist/models/waitlist_registration.dart';
import 'package:astromett/features/waitlist/repositories/mock_waitlist_repository.dart';
import 'package:astromett/features/waitlist/repositories/supabase_waitlist_repository.dart';
import 'package:astromett/features/waitlist/services/waitlist_service.dart';
import 'package:astromett/features/waitlist/validators/waitlist_validator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('WaitlistRegistration model tests', () {
    final timestamp = DateTime.utc(2026, 12, 11, 12, 30, 0);

    test('serializes toJson and deserializes fromJson with all fields', () {
      final registration = WaitlistRegistration(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneNumber: '9876543210',
        age: 26,
        gender: 'Female',
        city: 'Bengaluru',
        promoConsent: true,
        willingToPayForExtraFeatures: 'Yes, definitely.',
        createdAt: timestamp,
      );

      final json = registration.toJson();
      expect(json['full_name'], 'Aria Sharma');
      expect(json['email'], 'aria@example.com');
      expect(json['country_code'], '+91');
      expect(json['phone_number'], '9876543210');
      expect(json['age'], 26);
      expect(json['gender'], 'Female');
      expect(json['city'], 'Bengaluru');
      expect(json['promo_consent'], isTrue);
      expect(
        json['willing_to_pay_for_extra_features'],
        'Yes, definitely.',
      );
      expect(json['created_at'], timestamp.toIso8601String());

      final restored = WaitlistRegistration.fromJson(json);
      expect(restored.fullName, registration.fullName);
      expect(restored.email, registration.email);
      expect(restored.countryCode, registration.countryCode);
      expect(restored.phoneNumber, registration.phoneNumber);
      expect(restored.age, registration.age);
      expect(restored.gender, registration.gender);
      expect(restored.city, registration.city);
      expect(restored.promoConsent, registration.promoConsent);
      expect(
        restored.willingToPayForExtraFeatures,
        registration.willingToPayForExtraFeatures,
      );
      expect(restored.createdAt, timestamp);
    });

    test('handles null willingness-to-pay value cleanly', () {
      final registration = WaitlistRegistration(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneNumber: '9876543210',
        age: 26,
        promoConsent: false,
        willingToPayForExtraFeatures: null,
        createdAt: timestamp,
      );

      final json = registration.toJson();
      expect(json.containsKey('willing_to_pay_for_extra_features'), isTrue);
      expect(json['willing_to_pay_for_extra_features'], isNull);

      final restored = WaitlistRegistration.fromJson(json);
      expect(restored.willingToPayForExtraFeatures, isNull);
      expect(restored.gender, isNull);
      expect(restored.city, isNull);
    });

    test('round-trips all four willingness-to-pay answers as strings', () {
      for (final option in WaitlistValidator.willingToPayOptions) {
        final registration = WaitlistRegistration(
          fullName: 'Aria Sharma',
          email: 'aria@example.com',
          countryCode: '+91',
          phoneNumber: '9876543210',
          age: 26,
          promoConsent: false,
          willingToPayForExtraFeatures: option,
          createdAt: timestamp,
        );

        final restored = WaitlistRegistration.fromJson(registration.toJson());
        expect(restored.willingToPayForExtraFeatures, option);
      }
    });
  });

  group('WaitlistValidator tests', () {
    test('accepts valid registration with skipped optional question', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '98765 43210',
        ageRaw: '25',
        willingToPayForExtraFeatures: null,
      );
      expect(result.isValid, isTrue);
      expect(result.errorMessage, isNull);
    });

    test('rejects invalid email', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'bad-email',
        phoneRaw: '9876543210',
        ageRaw: '25',
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, WaitlistErrorCode.invalidEmail);
      expect(result.emailInvalid, isTrue);
    });

    test('rejects invalid phone number', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '12345',
        ageRaw: '25',
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, WaitlistErrorCode.invalidPhoneNumber);
      expect(result.phoneInvalid, isTrue);
    });

    test('rejects invalid age', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '9876543210',
        ageRaw: '17',
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, WaitlistErrorCode.invalidAge);
      expect(result.ageInvalid, isTrue);
    });

    test('rejects invalid willingness-to-pay answer', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '9876543210',
        ageRaw: '25',
        willingToPayForExtraFeatures: 'Definitely free only',
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, WaitlistErrorCode.invalidWillingnessToPay);
      expect(result.willingToPayInvalid, isTrue);
    });
  });

  group('MockWaitlistRepository & WaitlistService tests', () {
    test('submits valid registration to mock repository', () async {
      final repo = MockWaitlistRepository(simulatedDelay: Duration.zero);
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: '  Aria Sharma ',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '98765 43210',
        ageRaw: '26',
        gender: 'Female',
        city: 'Bengaluru',
        promoConsent: true,
        willingToPayForExtraFeatures:
            'Maybe, depending on the features and pricing.',
      );

      expect(result.isSuccess, isTrue);
      expect(result.isMockSubmission, isTrue);
      expect(result.registration, isNotNull);
      expect(result.registration!.fullName, 'Aria Sharma');
      expect(result.registration!.phoneNumber, '9876543210');
      expect(
        result.registration!.willingToPayForExtraFeatures,
        'Maybe, depending on the features and pricing.',
      );
      expect(repo.mockSubmissions.length, 1);
    });

    test('detects duplicate email on repeat submission and trigger email',
        () async {
      final repo = MockWaitlistRepository(simulatedDelay: Duration.zero);
      final service = WaitlistService(repository: repo);

      final first = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );
      expect(first.isSuccess, isTrue);

      final second = await service.register(
        fullName: 'Aria Two',
        email: 'ARIA@example.com',
        countryCode: '+91',
        phoneRaw: '9876500000',
        ageRaw: '27',
        promoConsent: false,
      );
      expect(second.isSuccess, isFalse);
      expect(second.errorCode, WaitlistErrorCode.duplicateEmail);
      expect(
        second.errorMessage,
        'This email address is already on the waitlist.',
      );

      final triggered = await service.register(
        fullName: 'Trigger User',
        email: MockWaitlistRepository.triggerDuplicateEmail,
        countryCode: '+91',
        phoneRaw: '9876511111',
        ageRaw: '27',
        promoConsent: false,
      );
      expect(triggered.isSuccess, isFalse);
      expect(triggered.errorCode, WaitlistErrorCode.duplicateEmail);
    });

    test('detects duplicate phone number', () async {
      final repo = MockWaitlistRepository(simulatedDelay: Duration.zero);
      final service = WaitlistService(repository: repo);

      await service.register(
        fullName: 'First User',
        email: 'first@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      final duplicatePhone = await service.register(
        fullName: 'Second User',
        email: 'second@example.com',
        countryCode: '+91',
        phoneRaw: '98765 43210',
        ageRaw: '28',
        promoConsent: false,
      );

      expect(duplicatePhone.isSuccess, isFalse);
      expect(duplicatePhone.errorCode, WaitlistErrorCode.duplicatePhoneNumber);
      expect(
        duplicatePhone.errorMessage,
        'This phone number is already registered on the waitlist.',
      );
    });

    test('handles simulated network failure gracefully', () async {
      final repo = MockWaitlistRepository(
        simulatedDelay: Duration.zero,
        simulateNetworkFailure: true,
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.networkFailure);
      expect(
        result.errorMessage,
        'Unable to reach the server right now. Please check your connection and try again.',
      );
    });

    test('handles unexpected repository errors without leaking stack traces',
        () async {
      final repo = MockWaitlistRepository(
        simulatedDelay: Duration.zero,
        simulateUnexpectedError: true,
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.unexpected);
      expect(
        result.errorMessage,
        'Something went wrong. Please try again in a moment.',
      );
    });
  });

  group('SupabaseConfig tests', () {
    test('rejects missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY', () {
      const bothMissing = SupabaseConfig(url: '', publishableKey: '');
      expect(bothMissing.isValid, isFalse);
      expect(bothMissing.validate(), contains('SUPABASE_URL'));
      expect(bothMissing.validate(), contains('SUPABASE_PUBLISHABLE_KEY'));

      const urlMissing = SupabaseConfig(
        url: '',
        publishableKey: 'sb_publishable_test_key',
      );
      expect(urlMissing.isValid, isFalse);
      expect(urlMissing.validate(), contains('SUPABASE_URL'));

      const keyMissing = SupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: '',
      );
      expect(keyMissing.isValid, isFalse);
      expect(keyMissing.validate(), contains('SUPABASE_PUBLISHABLE_KEY'));
    });

    test('rejects invalid URL or secret/service_role keys', () {
      const invalidUrl = SupabaseConfig(
        url: 'not-a-url',
        publishableKey: 'sb_publishable_test_key',
      );
      expect(invalidUrl.isValid, isFalse);

      const secretKey = SupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_secret_not_for_client',
      );
      expect(secretKey.isValid, isFalse);

      final serviceRoleHeader =
          base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
      final serviceRolePayload = base64Url
          .encode(utf8.encode('{"role":"service_role","ref":"demo"}'));
      final serviceRoleJwt = '$serviceRoleHeader.$serviceRolePayload.sig';
      final serviceConfig = SupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: serviceRoleJwt,
      );
      expect(serviceConfig.isValid, isFalse);
    });

    test('accepts valid HTTPS URL and publishable key', () {
      const config = SupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_publishable_test_key',
      );
      expect(config.isValid, isTrue);
      expect(config.validate(), isNull);
    });
  });

  group('SupabaseWaitlistRepository & WaitlistService tests', () {
    test('WaitlistService defaults to non-mock Supabase repository', () async {
      final service = WaitlistService();
      expect(service.isMock, isFalse);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.isMockSubmission, isFalse);
      expect(result.errorCode, WaitlistErrorCode.missingConfiguration);
    });

    test('submits normalized payload with exact Supabase column names',
        () async {
      Map<String, dynamic>? capturedPayload;
      final repo = SupabaseWaitlistRepository(
        insertHandler: (payload) async {
          capturedPayload = payload;
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: '  Aria Sharma ',
        email: ' aria@example.com ',
        countryCode: '+91',
        phoneRaw: '98765 43210',
        ageRaw: '26',
        gender: '   ',
        city: '  ',
        promoConsent: true,
        willingToPayForExtraFeatures: null,
      );

      expect(result.isSuccess, isTrue);
      expect(result.isMockSubmission, isFalse);
      expect(capturedPayload, isNotNull);
      expect(capturedPayload!['full_name'], 'Aria Sharma');
      expect(capturedPayload!['email'], 'aria@example.com');
      expect(capturedPayload!['country_code'], '+91');
      expect(capturedPayload!['phone_number'], '9876543210');
      expect(capturedPayload!['age'], 26);
      expect(capturedPayload!['gender'], isNull);
      expect(capturedPayload!['city'], isNull);
      expect(capturedPayload!['promo_consent'], isTrue);
      expect(capturedPayload!['willing_to_pay_for_extra_features'], isNull);
      expect(capturedPayload!['created_at'], isA<String>());
    });

    test('submits all four willingness-to-pay options cleanly', () async {
      final capturedOptions = <String?>[];
      final repo = SupabaseWaitlistRepository(
        insertHandler: (payload) async {
          capturedOptions.add(
            payload['willing_to_pay_for_extra_features'] as String?,
          );
        },
      );
      final service = WaitlistService(repository: repo);

      for (var i = 0; i < WaitlistValidator.willingToPayOptions.length; i++) {
        final option = WaitlistValidator.willingToPayOptions[i];
        final result = await service.register(
          fullName: 'Aria Sharma',
          email: 'aria$i@example.com',
          countryCode: '+91',
          phoneRaw: '987654321$i',
          ageRaw: '26',
          gender: 'Female',
          city: 'Bengaluru',
          promoConsent: false,
          willingToPayForExtraFeatures: option,
        );
        expect(result.isSuccess, isTrue);
      }

      expect(capturedOptions, WaitlistValidator.willingToPayOptions);
    });

    test('maps duplicate email PostgrestException (23505) to friendly error',
        () async {
      final repo = SupabaseWaitlistRepository(
        insertHandler: (_) async {
          throw const PostgrestException(
            message:
                'duplicate key value violates unique constraint "unique_waitlist_email"',
            code: '23505',
            details: 'Key (lower(email))=(aria@example.com) already exists.',
          );
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.duplicateEmail);
      expect(
        result.errorMessage,
        'This email address is already on the waitlist.',
      );
      expect(result.errorMessage, isNot(contains('unique_waitlist_email')));
    });

    test('maps duplicate phone PostgrestException (23505) to friendly error',
        () async {
      final repo = SupabaseWaitlistRepository(
        insertHandler: (_) async {
          throw const PostgrestException(
            message:
                'duplicate key value violates unique constraint "unique_waitlist_phone"',
            code: '23505',
            details:
                'Key (country_code, phone_number)=(+91, 9876543210) already exists.',
          );
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.duplicatePhoneNumber);
      expect(
        result.errorMessage,
        'This phone number is already registered on the waitlist.',
      );
      expect(result.errorMessage, isNot(contains('unique_waitlist_phone')));
    });

    test('maps network timeout and fetch errors to networkFailure', () async {
      final repo = SupabaseWaitlistRepository(
        insertHandler: (_) async {
          throw TimeoutException('Request timed out');
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.networkFailure);
      expect(
        result.errorMessage,
        'Unable to reach the server right now. Please check your connection and try again.',
      );
    });

    test('maps Supabase 503 and RLS permission errors to serviceUnavailable',
        () async {
      final repo = SupabaseWaitlistRepository(
        insertHandler: (_) async {
          throw const PostgrestException(
            message: 'upstream connect error or disconnect/reset before headers',
            code: '503',
          );
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.serviceUnavailable);
      expect(
        result.errorMessage,
        'Our waitlist service is temporarily unavailable. Please try again in a moment.',
      );
    });

    test('maps malformed response to invalidResponse without leaking raw body',
        () async {
      final repo = SupabaseWaitlistRepository(
        insertHandler: (_) async {
          throw const PostgrestException(
            message: '<html>Bad Gateway</html>',
            code: '201',
          );
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.invalidResponse);
      expect(
        result.errorMessage,
        'Received an unexpected response from the server. Please try again in a moment.',
      );
      expect(result.errorMessage, isNot(contains('<html>')));
    });

    test('rejects invalid form data before calling repository', () async {
      var called = false;
      final repo = SupabaseWaitlistRepository(
        insertHandler: (_) async {
          called = true;
        },
      );
      final service = WaitlistService(repository: repo);

      final result = await service.register(
        fullName: 'Aria Sharma',
        email: 'not-an-email',
        countryCode: '+91',
        phoneRaw: '9876543210',
        ageRaw: '26',
        promoConsent: false,
      );

      expect(called, isFalse);
      expect(result.isSuccess, isFalse);
      expect(result.errorCode, WaitlistErrorCode.invalidEmail);
    });
  });
}
