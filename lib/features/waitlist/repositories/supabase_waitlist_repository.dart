import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/errors/waitlist_exception.dart';
import '../models/waitlist_registration.dart';
import '../validators/waitlist_validator.dart';
import 'waitlist_repository.dart';

/// Supabase-backed repository for storing pre-launch waitlist registrations
/// in `public.waitlist_registrations`.
class SupabaseWaitlistRepository implements WaitlistRepository {
  SupabaseWaitlistRepository({
    this._client,
    this._insertHandler,
    this._config,
    this._isInitializedOverride,
  });

  /// Target Supabase table for waitlist entries.
  static const String tableName = 'waitlist_registrations';

  static const String _missingConfigUserMessage =
      'Waitlist registration is currently unavailable due to a configuration issue. Please try again later.';
  static const String _networkErrorUserMessage =
      'Unable to reach the server right now. Please check your connection and try again.';
  static const String _unavailableUserMessage =
      'Our waitlist service is temporarily unavailable. Please try again in a moment.';
  static const String _invalidResponseUserMessage =
      'Received an unexpected response from the server. Please try again in a moment.';
  static const String _unexpectedErrorUserMessage =
      'Something went wrong. Please try again in a moment.';

  final SupabaseClient? _client;
  final Future<void> Function(Map<String, dynamic> payload)? _insertHandler;
  final SupabaseConfig? _config;
  final bool? _isInitializedOverride;

  @override
  bool get isMock => false;

  @override
  Future<WaitlistRegistration> submitRegistration(
    WaitlistRegistration registration,
  ) async {
    final normalized = _normalizeRegistration(registration);
    final payload = normalized.toJson();

    try {
      if (_insertHandler != null) {
        await _insertHandler(payload);
        return normalized;
      }

      if (_client != null) {
        if (_config != null && !_config.isValid) {
          throw const WaitlistException(
            code: WaitlistErrorCode.missingConfiguration,
            userMessage: _missingConfigUserMessage,
          );
        }
        if (_isInitializedOverride == false) {
          throw const WaitlistException(
            code: WaitlistErrorCode.missingConfiguration,
            userMessage: _missingConfigUserMessage,
          );
        }
        await _client.from(tableName).insert(payload);
        return normalized;
      }

      final effectiveConfig = _config ?? SupabaseConfig.fromEnvironment();
      if (!effectiveConfig.isValid) {
        throw const WaitlistException(
          code: WaitlistErrorCode.missingConfiguration,
          userMessage: _missingConfigUserMessage,
        );
      }

      final isInitialized =
          _isInitializedOverride ?? SupabaseBootstrapState.isInitialized;
      if (!isInitialized) {
        throw const WaitlistException(
          code: WaitlistErrorCode.missingConfiguration,
          userMessage: _missingConfigUserMessage,
        );
      }

      // Insert with minimal return representation; anonymous users are allowed
      // to INSERT only and have no SELECT permission under RLS.
      await Supabase.instance.client.from(tableName).insert(payload);
      return normalized;
    } on WaitlistException {
      rethrow;
    } catch (error) {
      throw _mapError(error);
    }
  }

  WaitlistRegistration _normalizeRegistration(
    WaitlistRegistration registration,
  ) {
    final trimmedGender = registration.gender?.trim();
    final trimmedCity = registration.city?.trim();
    final trimmedWillingness =
        registration.willingToPayForExtraFeatures?.trim();

    return registration.copyWith(
      fullName: registration.fullName.trim(),
      email: registration.email.trim(),
      countryCode: registration.countryCode.trim(),
      phoneNumber: WaitlistValidator.extractPhoneDigits(
        registration.phoneNumber,
      ),
      gender:
          (trimmedGender == null || trimmedGender.isEmpty) ? null : trimmedGender,
      city: (trimmedCity == null || trimmedCity.isEmpty) ? null : trimmedCity,
      willingToPayForExtraFeatures:
          (trimmedWillingness == null || trimmedWillingness.isEmpty)
              ? null
              : trimmedWillingness,
      createdAt: registration.createdAt.toUtc(),
    );
  }

  WaitlistException _mapError(Object error) {
    if (error is PostgrestException) {
      return _mapPostgrestException(error);
    }

    if (error is FormatException || error is TypeError) {
      return WaitlistException(
        code: WaitlistErrorCode.invalidResponse,
        userMessage: _invalidResponseUserMessage,
        cause: error,
      );
    }

    if (error is TimeoutException || _looksLikeNetworkError(error)) {
      return WaitlistException(
        code: WaitlistErrorCode.networkFailure,
        userMessage: _networkErrorUserMessage,
        cause: error,
      );
    }

    if (error is AssertionError || error is StateError) {
      final text = error.toString().toLowerCase();
      if (text.contains('supabase') && text.contains('initialize')) {
        return WaitlistException(
          code: WaitlistErrorCode.missingConfiguration,
          userMessage: _missingConfigUserMessage,
          cause: error,
        );
      }
    }

    return WaitlistException(
      code: WaitlistErrorCode.unexpected,
      userMessage: _unexpectedErrorUserMessage,
      cause: error,
    );
  }

  WaitlistException _mapPostgrestException(PostgrestException error) {
    final code = (error.code ?? '').trim();
    final combined =
        '${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
            .toLowerCase();

    // Unique constraint violation (email or country_code + phone_number).
    if (code == '23505') {
      if (combined.contains('unique_waitlist_email') ||
          combined.contains('email')) {
        return WaitlistException(
          code: WaitlistErrorCode.duplicateEmail,
          userMessage: 'This email address is already on the waitlist.',
          cause: error,
        );
      }
      if (combined.contains('unique_waitlist_phone') ||
          combined.contains('phone') ||
          combined.contains('country_code')) {
        return WaitlistException(
          code: WaitlistErrorCode.duplicatePhoneNumber,
          userMessage:
              'This phone number is already registered on the waitlist.',
          cause: error,
        );
      }
      return WaitlistException(
        code: WaitlistErrorCode.duplicateEmail,
        userMessage: 'You are already registered on the waitlist.',
        cause: error,
      );
    }

    // Check constraint, not-null, or type format violation.
    if (code == '23514' || code == '23502' || code == '22P02') {
      if (combined.contains('age')) {
        return WaitlistException(
          code: WaitlistErrorCode.invalidAge,
          userMessage: 'Please enter a valid age (18 or older).',
          cause: error,
        );
      }
      if (combined.contains('gender')) {
        return WaitlistException(
          code: WaitlistErrorCode.invalidGender,
          userMessage: 'Please select a valid gender option.',
          cause: error,
        );
      }
      if (combined.contains('willing_to_pay')) {
        return WaitlistException(
          code: WaitlistErrorCode.invalidWillingnessToPay,
          userMessage: 'Please select a valid option for premium features.',
          cause: error,
        );
      }
      return WaitlistException(
        code: WaitlistErrorCode.unexpected,
        userMessage: 'Please review your registration details and try again.',
        cause: error,
      );
    }

    // PostgREST wraps non-JSON 2xx proxy/gateway responses with status code '200'/'201'/'204'.
    if (code.startsWith('20')) {
      return WaitlistException(
        code: WaitlistErrorCode.invalidResponse,
        userMessage: _invalidResponseUserMessage,
        cause: error,
      );
    }

    // Service unavailable, rate limit, connection, or permission/auth misconfiguration.
    final numericStatus = int.tryParse(code);
    if ((numericStatus != null &&
            (numericStatus >= 500 ||
                numericStatus == 429 ||
                numericStatus == 401 ||
                numericStatus == 403 ||
                numericStatus == 404)) ||
        code == '42501' ||
        code.startsWith('PGRST') ||
        code.startsWith('08') ||
        code.startsWith('53') ||
        code.startsWith('54') ||
        code.startsWith('57') ||
        code.startsWith('58')) {
      return WaitlistException(
        code: WaitlistErrorCode.serviceUnavailable,
        userMessage: _unavailableUserMessage,
        cause: error,
      );
    }

    return WaitlistException(
      code: WaitlistErrorCode.unexpected,
      userMessage: _unexpectedErrorUserMessage,
      cause: error,
    );
  }

  bool _looksLikeNetworkError(Object error) {
    final typeName = error.runtimeType.toString().toLowerCase();
    final message = error.toString().toLowerCase();

    if (typeName.contains('clientexception') ||
        typeName.contains('socketexception') ||
        typeName.contains('handshakeexception') ||
        typeName.contains('httpexception')) {
      return true;
    }

    return message.contains('failed to fetch') ||
        message.contains('xmlhttprequest') ||
        message.contains('networkerror') ||
        message.contains('socketexception') ||
        message.contains('connection refused') ||
        message.contains('connection reset') ||
        message.contains('connection closed') ||
        message.contains('failed host lookup') ||
        message.contains('network is unreachable');
  }
}
