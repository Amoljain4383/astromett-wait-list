import 'dart:convert';

/// Compile-time Supabase configuration loaded via `--dart-define`.
class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.publishableKey,
  });

  final String url;
  final String publishableKey;

  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Loads `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` from `--dart-define`.
  factory SupabaseConfig.fromEnvironment() {
    return const SupabaseConfig(
      url: _envUrl,
      publishableKey: _envPublishableKey,
    );
  }

  /// Validates that credentials are present, properly formatted, and safe
  /// to embed in a Flutter Web client bundle.
  ///
  /// Returns `null` if valid, or a non-sensitive diagnostic description.
  String? validate() {
    final trimmedUrl = url.trim();
    final trimmedKey = publishableKey.trim();

    if (trimmedUrl.isEmpty && trimmedKey.isEmpty) {
      return 'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY compile-time configuration.';
    }
    if (trimmedUrl.isEmpty) {
      return 'Missing SUPABASE_URL compile-time configuration.';
    }
    if (trimmedKey.isEmpty) {
      return 'Missing SUPABASE_PUBLISHABLE_KEY compile-time configuration.';
    }

    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return 'Invalid SUPABASE_URL configuration. Expected a valid http/https URL.';
    }

    if (trimmedKey.startsWith('sb_secret_') ||
        _looksLikeServiceRoleJwt(trimmedKey)) {
      return 'Invalid Supabase key: secret or service_role keys must not be used in Flutter Web.';
    }

    return null;
  }

  bool get isValid => validate() == null;

  static bool _looksLikeServiceRoleJwt(String key) {
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payloadJson = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(payloadJson);
      if (payload is Map<String, dynamic>) {
        final role = payload['role']?.toString().toLowerCase();
        return role == 'service_role' || role == 'supabase_admin';
      }
    } catch (_) {
      // Non-JWT or opaque publishable key formats are permitted.
    }
    return false;
  }
}

/// Tracks whether `Supabase.initialize()` succeeded during app startup.
abstract final class SupabaseBootstrapState {
  static bool _initialized = false;
  static String? _configurationError;

  static bool get isInitialized => _initialized;
  static String? get configurationError => _configurationError;

  static void markInitialized() {
    _initialized = true;
    _configurationError = null;
  }

  static void markFailed(String error) {
    _initialized = false;
    _configurationError = error;
  }
}
