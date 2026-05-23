// ─────────────────────────────────────────────────────────────────────────────
// UserProfile — response from GET /profile/me
// Works for both CLIENT and TRANSPORTEUR roles.
// ─────────────────────────────────────────────────────────────────────────────

class UserProfile {
  const UserProfile({
    required this.id,
    required this.userId,
    this.mobile,
    this.avatarUrl,
    this.language = 'en',
    this.timezone,
    this.companyName,
    this.companyRegistrationId,
    required this.user,
  });

  final String id;
  final String userId;
  final String? mobile;
  final String? avatarUrl;
  final String language; // 'fr' | 'en' | 'de' | 'ar' ...
  final String? timezone;
  final String? companyName;
  final String? companyRegistrationId;
  final ProfileUser user;

  // ── Convenience getters ──────────────────────────

  String get firstName => user.firstName;
  String get lastName => user.lastName;
  String get fullName => '${user.firstName} ${user.lastName}'.trim();
  String get email => user.email;
  String get phone => user.phone ?? mobile ?? '';
  String get role => user.role; // 'CLIENT' | 'TRANSPORTEUR'
  bool get isPartner => role == 'TRANSPORTEUR';

  /// Human-readable language name derived from the language code.
  String get languageLabel => _langLabel(language);

  static String _langLabel(String code) => switch (code.toLowerCase()) {
    'fr' => 'Français (French)',
    'en' => 'English',
    'de' => 'Deutsch',
    'es' => 'Español (Spanish)',
    'it' => 'Italiano (Italian)',
    'se' || 'sv' => 'Svenska (Swedish)',
    _ => code.toUpperCase(),
  };

  UserProfile copyWith({String? avatarUrl}) => UserProfile(
    id: id,
    userId: userId,
    mobile: mobile,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    language: language,
    timezone: timezone,
    companyName: companyName,
    companyRegistrationId: companyRegistrationId,
    user: user,
  );

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      userId: json['userId'] as String,
      mobile: json['mobile'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      language: (json['language'] as String?) ?? 'en',
      timezone: json['timezone'] as String?,
      companyName: json['companyName'] as String?,
      companyRegistrationId: json['companyRegistrationId'] as String?,
      user: ProfileUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class ProfileUser {
  const ProfileUser({
    required this.id,
    required this.email,
    required this.role,
    this.phone,
    required this.firstName,
    required this.lastName,
    this.companyName,
    this.companyRegistrationId,
    this.status = 'ACTIVE',
    this.addresses = const [],
  });

  final String id;
  final String email;
  final String role;
  final String? phone;
  final String firstName;
  final String lastName;
  final String? companyName;
  final String? companyRegistrationId;
  final String status;
  final List<UserAddress> addresses;

  factory ProfileUser.fromJson(Map<String, dynamic> json) {
    final rawAddresses = json['addresses'] as List<dynamic>? ?? [];
    return ProfileUser(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      phone: json['phone'] as String?,
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      companyName: json['companyName'] as String?,
      companyRegistrationId: json['companyRegistrationId'] as String?,
      status: (json['status'] as String?) ?? 'ACTIVE',
      addresses: rawAddresses
          .map((a) => UserAddress.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }
}

class UserAddress {
  const UserAddress({
    required this.id,
    required this.userId,
    required this.label,
    required this.address,
    this.postalCode,
    required this.city,
    required this.country,
    this.lat,
    this.lng,
    this.isDefault = false,
  });

  final String id;
  final String userId;
  final String label; // 'HOME' | 'WAREHOUSE' | 'OFFICE' ...
  final String address; // street address
  final String? postalCode;
  final String city;
  final String country;
  final double? lat;
  final double? lng;
  final bool isDefault;

  String get displayLabel {
    if (label.isEmpty) return label;
    return label[0].toUpperCase() + label.substring(1).toLowerCase();
  }

  String get fullAddress => '$address, $city, $country';

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      id: json['id'] as String,
      userId: (json['userId'] as String?) ?? '',
      label: (json['label'] as String?) ?? 'HOME',
      address: (json['address'] as String?) ?? '',
      postalCode: json['postalCode'] as String?,
      city: (json['city'] as String?) ?? '',
      country: (json['country'] as String?) ?? '',
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      isDefault: (json['isDefault'] as bool?) ?? false,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ProfileUpdateRequest — body for PATCH /profile/me
// ─────────────────────────────────────────────────────────────────────────────

class ProfileUpdateRequest {
  const ProfileUpdateRequest({
    this.firstName,
    this.lastName,
    this.mobile,
    this.language,
    this.address,
    this.postalCode,
    this.city,
    this.country,
    this.companyName,
  });

  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? language;
  final String? address;
  final String? postalCode;
  final String? city;
  final String? country;
  final String? companyName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (firstName != null) map['firstName'] = firstName;
    if (lastName != null) map['lastName'] = lastName;
    if (mobile != null) map['mobile'] = mobile;
    if (language != null) map['language'] = language;
    if (address != null) map['address'] = address;
    if (postalCode != null) map['postalCode'] = postalCode;
    if (city != null) map['city'] = city;
    if (country != null) map['country'] = country;
    if (companyName != null) map['companyName'] = companyName;
    return map;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AddressRequest — body for POST /profile/addresses and PATCH /profile/addresses/{id}
// ─────────────────────────────────────────────────────────────────────────────

class AddressRequest {
  const AddressRequest({
    required this.label,
    required this.address,
    this.postalCode,
    required this.city,
    required this.country,
    this.isDefault = false,
  });

  final String label;
  final String address;
  final String? postalCode;
  final String city;
  final String country;
  final bool isDefault;

  Map<String, dynamic> toJson() => {
    'label': label.toUpperCase(),
    'address': address,
    if (postalCode != null && postalCode!.isNotEmpty) 'postalCode': postalCode,
    'city': city,
    'country': country,
    'isDefault': isDefault,
  };
}
