import '../../../core/errors/waitlist_exception.dart';
import '../models/waitlist_registration.dart';
import 'waitlist_repository.dart';

/// Temporary Phase 2 mock repository for waitlist registration testing.
///
/// IMPORTANT: This repository stores entries in memory only. It does NOT
/// connect to Supabase or persist registrations to a real database.
class MockWaitlistRepository implements WaitlistRepository {
  MockWaitlistRepository({
    this.simulatedDelay = const Duration(milliseconds: 650),
    this.simulateNetworkFailure = false,
    this.simulateUnexpectedError = false,
  });

  final Duration simulatedDelay;
  final bool simulateNetworkFailure;
  final bool simulateUnexpectedError;

  /// Magic values for manual/QA testing of specific mock error paths.
  static const String triggerNetworkFailureEmail = 'fail@astromett.test';
  static const String triggerDuplicateEmail = 'duplicate@astromett.test';
  static const String triggerDuplicatePhoneDigits = '9999999999';

  final Set<String> _submittedEmails = <String>{};
  final Set<String> _submittedPhones = <String>{};
  final List<WaitlistRegistration> _mockStore = <WaitlistRegistration>[];

  /// Read-only view of in-memory mock submissions for testing/debugging.
  List<WaitlistRegistration> get mockSubmissions =>
      List<WaitlistRegistration>.unmodifiable(_mockStore);

  @override
  bool get isMock => true;

  @override
  Future<WaitlistRegistration> submitRegistration(
    WaitlistRegistration registration,
  ) async {
    await Future<void>.delayed(simulatedDelay);

    if (simulateUnexpectedError) {
      throw StateError('Simulated unexpected repository exception');
    }

    final normalizedEmail = registration.email.trim().toLowerCase();
    final fullPhone = '${registration.countryCode}${registration.phoneNumber}';

    if (simulateNetworkFailure ||
        normalizedEmail == triggerNetworkFailureEmail) {
      throw const WaitlistException(
        code: WaitlistErrorCode.networkFailure,
        userMessage:
            'Unable to reach the server right now. Please check your connection and try again.',
      );
    }

    if (normalizedEmail == triggerDuplicateEmail ||
        _submittedEmails.contains(normalizedEmail)) {
      throw const WaitlistException(
        code: WaitlistErrorCode.duplicateEmail,
        userMessage: 'This email address is already on the waitlist.',
      );
    }

    if (registration.phoneNumber == triggerDuplicatePhoneDigits ||
        _submittedPhones.contains(fullPhone)) {
      throw const WaitlistException(
        code: WaitlistErrorCode.duplicatePhoneNumber,
        userMessage: 'This phone number is already registered on the waitlist.',
      );
    }

    final saved = registration.copyWith(createdAt: DateTime.now().toUtc());
    _submittedEmails.add(normalizedEmail);
    _submittedPhones.add(fullPhone);
    _mockStore.add(saved);
    return saved;
  }
}
