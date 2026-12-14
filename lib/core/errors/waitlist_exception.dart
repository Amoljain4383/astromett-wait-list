/// Categorized error codes for waitlist validation and submission failures.
enum WaitlistErrorCode {
  invalidName,
  invalidEmail,
  invalidCountryCode,
  invalidPhoneNumber,
  invalidAge,
  invalidGender,
  invalidCity,
  invalidWillingnessToPay,
  duplicateEmail,
  duplicatePhoneNumber,
  networkFailure,
  serviceUnavailable,
  invalidResponse,
  missingConfiguration,
  unexpected,
}

/// Domain exception carrying a user-friendly message without exposing
/// internal stack traces or infrastructure details.
class WaitlistException implements Exception {
  const WaitlistException({
    required this.code,
    required this.userMessage,
    this.cause,
  });

  final WaitlistErrorCode code;
  final String userMessage;
  final Object? cause;

  @override
  String toString() => 'WaitlistException($code): $userMessage';
}
