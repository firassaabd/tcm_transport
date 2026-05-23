class Recipient {
  const Recipient({
    required this.id,
    required this.clientId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    required this.address,
    required this.city,
    required this.country,
    this.postalCode,
  });

  final String id;
  final String clientId;
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String address;
  final String city;
  final String country;
  final String? postalCode;

  String get fullName => '$firstName $lastName'.trim();
  String get cityCountry => '$city, $country';

  factory Recipient.fromJson(Map<String, dynamic> json) => Recipient(
    id: json['id'] as String,
    clientId: (json['clientId'] as String?) ?? '',
    firstName: (json['firstName'] as String?) ?? '',
    lastName: (json['lastName'] as String?) ?? '',
    phone: (json['phone'] as String?) ?? '',
    email: json['email'] as String?,
    address: (json['address'] as String?) ?? '',
    city: (json['city'] as String?) ?? '',
    country: (json['country'] as String?) ?? '',
    postalCode: json['postalCode'] as String?,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// RecipientRequest — body for POST and PATCH /client/recipients
// ─────────────────────────────────────────────────────────────────────────────

class RecipientRequest {
  const RecipientRequest({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    required this.address,
    required this.city,
    required this.country,
    this.postalCode,
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String address;
  final String city;
  final String country;
  final String? postalCode;

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'phone': phone,
    if (email != null && email!.isNotEmpty) 'email': email,
    'address': address,
    'city': city,
    'country': country,
    if (postalCode != null && postalCode!.isNotEmpty) 'postalCode': postalCode,
  };
}
