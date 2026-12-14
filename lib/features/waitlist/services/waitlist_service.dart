import '../../../core/errors/waitlist_exception.dart';
import '../../../core/utils/waitlist_result.dart';
import '../models/waitlist_registration.dart';
import '../repositories/supabase_waitlist_repository.dart';
import '../repositories/waitlist_repository.dart';
import '../validators/waitlist_validator.dart';

/// Application service orchestrating waitlist validation, model creation,
/// repository submission, and user-safe error handling.
class WaitlistService {
  WaitlistService({WaitlistRepository? repository})
      : _repository = repository ?? SupabaseWaitlistRepository();

  final WaitlistRepository _repository;

  /// Indicates whether submissions are handled by a mock repository.
  bool get isMock => _repository.isMock;

  /// Validates raw form inputs, builds a [WaitlistRegistration], and submits it
  /// through the configured [WaitlistRepository].
  Future<WaitlistSubmissionResult> register({
    required String fullName,
    required String email,
    required String countryCode,
    required String phoneRaw,
    required String ageRaw,
    String? gender,
    String? city,
    required bool promoConsent,
    String? willingToPayForExtraFeatures,
  }) async {
    final validation = WaitlistValidator.validate(
      fullName: fullName,
      email: email,
      countryCode: countryCode,
      phoneRaw: phoneRaw,
      ageRaw: ageRaw,
      gender: gender,
      city: city,
      willingToPayForExtraFeatures: willingToPayForExtraFeatures,
    );

    if (!validation.isValid) {
      return WaitlistSubmissionResult.failure(
        errorMessage: validation.errorMessage!,
        errorCode: validation.errorCode ?? WaitlistErrorCode.unexpected,
        isMockSubmission: _repository.isMock,
      );
    }

    final trimmedCity = city?.trim();
    final trimmedGender = gender?.trim();
    final registration = WaitlistRegistration(
      fullName: fullName.trim(),
      email: email.trim(),
      countryCode: countryCode.trim(),
      phoneNumber: WaitlistValidator.extractPhoneDigits(phoneRaw),
      age: int.parse(ageRaw.trim()),
      gender: (trimmedGender == null || trimmedGender.isEmpty)
          ? null
          : trimmedGender,
      city: (trimmedCity == null || trimmedCity.isEmpty) ? null : trimmedCity,
      promoConsent: promoConsent,
      willingToPayForExtraFeatures: willingToPayForExtraFeatures,
      createdAt: DateTime.now().toUtc(),
    );

    return submitRegistrationModel(registration);
  }

  /// Validates and submits an already-constructed [WaitlistRegistration] model.
  Future<WaitlistSubmissionResult> submitRegistrationModel(
    WaitlistRegistration registration,
  ) async {
    final validation = WaitlistValidator.validateRegistration(registration);
    if (!validation.isValid) {
      return WaitlistSubmissionResult.failure(
        errorMessage: validation.errorMessage!,
        errorCode: validation.errorCode ?? WaitlistErrorCode.unexpected,
        isMockSubmission: _repository.isMock,
      );
    }

    try {
      final saved = await _repository.submitRegistration(registration);
      return WaitlistSubmissionResult.success(
        registration: saved,
        isMockSubmission: _repository.isMock,
      );
    } on WaitlistException catch (e) {
      return WaitlistSubmissionResult.failure(
        errorMessage: e.userMessage,
        errorCode: e.code,
        isMockSubmission: _repository.isMock,
      );
    } catch (_) {
      return WaitlistSubmissionResult.failure(
        errorMessage: 'Something went wrong. Please try again in a moment.',
        errorCode: WaitlistErrorCode.unexpected,
        isMockSubmission: _repository.isMock,
      );
    }
  }
}
