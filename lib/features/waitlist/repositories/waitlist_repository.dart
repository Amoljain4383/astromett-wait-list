import '../models/waitlist_registration.dart';

/// Abstract contract for waitlist persistence.
///
/// Production builds use `SupabaseWaitlistRepository`. Tests may inject
/// `MockWaitlistRepository` or a test double.
abstract class WaitlistRepository {
  /// Indicates whether submissions are handled by a temporary mock store.
  bool get isMock;

  /// Submits a validated [WaitlistRegistration] and returns the stored record.
  Future<WaitlistRegistration> submitRegistration(
    WaitlistRegistration registration,
  );
}
