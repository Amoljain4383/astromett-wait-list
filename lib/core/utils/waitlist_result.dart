import '../../features/waitlist/models/waitlist_registration.dart';
import '../errors/waitlist_exception.dart';

/// Structured outcome returned by `WaitlistService` to the UI layer.
class WaitlistSubmissionResult {
  const WaitlistSubmissionResult._({
    required this.isSuccess,
    this.registration,
    this.errorMessage,
    this.errorCode,
    this.isMockSubmission = false,
  });

  factory WaitlistSubmissionResult.success({
    required WaitlistRegistration registration,
    bool isMockSubmission = false,
  }) {
    return WaitlistSubmissionResult._(
      isSuccess: true,
      registration: registration,
      isMockSubmission: isMockSubmission,
    );
  }

  factory WaitlistSubmissionResult.failure({
    required String errorMessage,
    required WaitlistErrorCode errorCode,
    bool isMockSubmission = false,
  }) {
    return WaitlistSubmissionResult._(
      isSuccess: false,
      errorMessage: errorMessage,
      errorCode: errorCode,
      isMockSubmission: isMockSubmission,
    );
  }

  final bool isSuccess;
  final WaitlistRegistration? registration;
  final String? errorMessage;
  final WaitlistErrorCode? errorCode;

  /// Explicitly marks whether this result came from the temporary mock repository.
  final bool isMockSubmission;
}
