import '../../../core/errors/waitlist_exception.dart';
import '../models/waitlist_registration.dart';

/// Result of validating all waitlist form fields, preserving the exact
/// error messages and field flags expected by the UI.
class WaitlistValidationResult {
  const WaitlistValidationResult({
    this.errorMessage,
    this.errorCode,
    this.fullNameInvalid = false,
    this.emailInvalid = false,
    this.countryCodeInvalid = false,
    this.phoneInvalid = false,
    this.ageInvalid = false,
    this.genderInvalid = false,
    this.cityInvalid = false,
    this.willingToPayInvalid = false,
  });

  final String? errorMessage;
  final WaitlistErrorCode? errorCode;
  final bool fullNameInvalid;
  final bool emailInvalid;
  final bool countryCodeInvalid;
  final bool phoneInvalid;
  final bool ageInvalid;
  final bool genderInvalid;
  final bool cityInvalid;
  final bool willingToPayInvalid;

  bool get isValid => errorMessage == null;
}

/// Reusable validation rules and canonical option lists for the Astromett waitlist.
abstract final class WaitlistValidator {
  static const List<CountryCodeOption> countryCodes = [
    CountryCodeOption(label: 'IN +91', dialCode: '+91'),
    CountryCodeOption(label: 'US +1', dialCode: '+1'),
    CountryCodeOption(label: 'UK +44', dialCode: '+44'),
    CountryCodeOption(label: 'AU +61', dialCode: '+61'),
    CountryCodeOption(label: 'SG +65', dialCode: '+65'),
    CountryCodeOption(label: 'AE +971', dialCode: '+971'),
  ];

  static const List<String> genderOptions = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  static const List<String> willingToPayOptions = [
    'Yes, definitely.',
    'Maybe, depending on the features and pricing.',
    'No, I prefer free features.',
    'Not sure yet.',
  ];

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _countryCodeRegex = RegExp(r'^\+\d{1,4}$');
  static final RegExp _nonDigitsRegex = RegExp(r'\D');

  /// Extracts digits only from a raw phone string.
  static String extractPhoneDigits(String rawPhone) {
    return rawPhone.replaceAll(_nonDigitsRegex, '');
  }

  static bool isValidFullName(String value) => value.trim().isNotEmpty;

  static bool isValidEmail(String value) =>
      _emailRegex.hasMatch(value.trim());

  static bool isValidCountryCode(String value) {
    final trimmed = value.trim();
    return countryCodes.any((c) => c.dialCode == trimmed) ||
        _countryCodeRegex.hasMatch(trimmed);
  }

  static bool isValidPhone(String rawPhone) {
    final digits = extractPhoneDigits(rawPhone);
    return digits.length >= 7 && digits.length <= 15;
  }

  static bool isValidAgeValue(int? age) =>
      age != null && age >= 18 && age <= 100;

  static bool isValidGender(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    return genderOptions.contains(value.trim());
  }

  static bool isValidCity(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    return value.trim().length <= 100;
  }

  /// Validates the optional willingness-to-pay answer.
  ///
  /// Null is valid when the user skips the question.
  static bool isValidWillingnessToPay(String? value) {
    if (value == null) return true;
    return willingToPayOptions.contains(value);
  }

  /// Validates raw form inputs in the exact order defined by the frontend.
  static WaitlistValidationResult validate({
    required String fullName,
    required String email,
    String countryCode = '+91',
    required String phoneRaw,
    required String ageRaw,
    String? gender,
    String? city,
    String? willingToPayForExtraFeatures,
  }) {
    final fullNameValid = isValidFullName(fullName);
    final emailValid = isValidEmail(email);
    final countryCodeValid = isValidCountryCode(countryCode);
    final phoneValid = isValidPhone(phoneRaw);
    final parsedAge = int.tryParse(ageRaw.trim());
    final ageValid = isValidAgeValue(parsedAge);
    final genderValid = isValidGender(gender);
    final cityValid = isValidCity(city);
    final willingToPayValid =
        isValidWillingnessToPay(willingToPayForExtraFeatures);

    String? errorMessage;
    WaitlistErrorCode? errorCode;

    if (!fullNameValid) {
      errorMessage = 'Please enter your full name.';
      errorCode = WaitlistErrorCode.invalidName;
    } else if (!emailValid) {
      errorMessage = 'Please enter a valid email address.';
      errorCode = WaitlistErrorCode.invalidEmail;
    } else if (!countryCodeValid) {
      errorMessage = 'Please select a valid country code.';
      errorCode = WaitlistErrorCode.invalidCountryCode;
    } else if (!phoneValid) {
      errorMessage = 'Please enter a valid phone number.';
      errorCode = WaitlistErrorCode.invalidPhoneNumber;
    } else if (!ageValid) {
      errorMessage = 'Please enter a valid age (18 or older).';
      errorCode = WaitlistErrorCode.invalidAge;
    } else if (!genderValid) {
      errorMessage = 'Please select a valid gender option.';
      errorCode = WaitlistErrorCode.invalidGender;
    } else if (!cityValid) {
      errorMessage = 'Please enter a valid city name (100 characters or fewer).';
      errorCode = WaitlistErrorCode.invalidCity;
    } else if (!willingToPayValid) {
      errorMessage = 'Please select a valid option for premium features.';
      errorCode = WaitlistErrorCode.invalidWillingnessToPay;
    }

    return WaitlistValidationResult(
      errorMessage: errorMessage,
      errorCode: errorCode,
      fullNameInvalid: !fullNameValid,
      emailInvalid: !emailValid,
      countryCodeInvalid: !countryCodeValid,
      phoneInvalid: !phoneValid,
      ageInvalid: !ageValid,
      genderInvalid: !genderValid,
      cityInvalid: !cityValid,
      willingToPayInvalid: !willingToPayValid,
    );
  }

  /// Validates a constructed [WaitlistRegistration] model.
  static WaitlistValidationResult validateRegistration(
    WaitlistRegistration registration,
  ) {
    return validate(
      fullName: registration.fullName,
      email: registration.email,
      countryCode: registration.countryCode,
      phoneRaw: registration.phoneNumber,
      ageRaw: registration.age.toString(),
      gender: registration.gender,
      city: registration.city,
      willingToPayForExtraFeatures: registration.willingToPayForExtraFeatures,
    );
  }
}
