/// Country code option for the waitlist phone input.
class CountryCodeOption {
  const CountryCodeOption({
    required this.label,
    required this.dialCode,
  });

  final String label;
  final String dialCode;
}

/// Complete pre-launch waitlist registration model mapped to database columns.
class WaitlistRegistration {
  const WaitlistRegistration({
    required this.fullName,
    required this.email,
    required this.countryCode,
    required this.phoneNumber,
    required this.age,
    this.gender,
    this.city,
    required this.promoConsent,
    this.willingToPayForExtraFeatures,
    required this.createdAt,
  });

  final String fullName;
  final String email;
  final String countryCode;
  final String phoneNumber;
  final int age;
  final String? gender;
  final String? city;
  final bool promoConsent;
  final String? willingToPayForExtraFeatures;
  final DateTime createdAt;

  /// Serializes this registration using exact database column keys.
  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'email': email,
      'country_code': countryCode,
      'phone_number': phoneNumber,
      'age': age,
      'gender': gender,
      'city': city,
      'promo_consent': promoConsent,
      'willing_to_pay_for_extra_features': willingToPayForExtraFeatures,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  /// Deserializes a registration from a JSON/database map with null safety.
  factory WaitlistRegistration.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'] as String?;
    final parsedCreatedAt = rawCreatedAt != null
        ? DateTime.parse(rawCreatedAt).toUtc()
        : DateTime.now().toUtc();

    final rawAge = json['age'];
    final parsedAge = rawAge is int ? rawAge : int.parse(rawAge.toString());

    return WaitlistRegistration(
      fullName: (json['full_name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      countryCode: (json['country_code'] as String?) ?? '+91',
      phoneNumber: (json['phone_number'] as String?) ?? '',
      age: parsedAge,
      gender: json['gender'] as String?,
      city: json['city'] as String?,
      promoConsent: (json['promo_consent'] as bool?) ?? false,
      willingToPayForExtraFeatures:
          json['willing_to_pay_for_extra_features'] as String?,
      createdAt: parsedCreatedAt,
    );
  }

  WaitlistRegistration copyWith({
    String? fullName,
    String? email,
    String? countryCode,
    String? phoneNumber,
    int? age,
    String? gender,
    String? city,
    bool? promoConsent,
    String? willingToPayForExtraFeatures,
    DateTime? createdAt,
  }) {
    return WaitlistRegistration(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      promoConsent: promoConsent ?? this.promoConsent,
      willingToPayForExtraFeatures:
          willingToPayForExtraFeatures ?? this.willingToPayForExtraFeatures,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
