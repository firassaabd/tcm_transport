// lib/features/auth/data/models/auth_response.dart

// ── Login response ──────────────────────────────────────────────────────────
// POST /auth/login → 201
// { "user": { "id": "...", "email": "...", "role": "CLIENT", "status": "ACTIVE" } }

class AuthResponse {
  const AuthResponse({required this.user});

  final AuthUser user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
  });

  final String id;
  final String email;
  final String role; // 'CLIENT' | 'TRANSPORTEUR'
  final String status; // 'ACTIVE' | 'PENDING' | 'SUSPENDED'

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
    );
  }
}

// ── Register response ───────────────────────────────────────────────────────
// POST /auth/register → 201
// { "message": "Registration successful. Please verify your email." }

class RegisterResponse {
  const RegisterResponse({required this.message});
  final String message;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      RegisterResponse(message: json['message'] as String);
}

// ── Register request ────────────────────────────────────────────────────────

class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    required this.role,
    this.firstName,
    this.lastName,
    this.mobile,
    this.companyName,
    this.country,
    this.language,
  });

  final String email;
  final String password;
  final String role; // 'CLIENT' | 'TRANSPORTEUR'
  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? companyName;
  final String? country; // ISO-3166-1 alpha-2, e.g. 'FR'
  final String? language; // 'fr' | 'en' | 'de' | 'es' | 'it' | 'se'

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'email': email,
      'password': password,
      'role': role,
    };
    if (firstName != null && firstName!.isNotEmpty) map['firstName'] = firstName;
    if (lastName != null && lastName!.isNotEmpty) map['lastName'] = lastName;
    if (mobile != null && mobile!.isNotEmpty) map['mobile'] = mobile;
    if (companyName != null && companyName!.isNotEmpty) {
      map['companyName'] = companyName;
    }
    if (country != null && country!.isNotEmpty) map['country'] = country;
    if (language != null) map['language'] = language;
    return map;
  }
}

// ── Country name → ISO-3166-1 alpha-2 map ───────────────────────────────────

const kCountryCodeMap = <String, String>{
  'Algeria': 'DZ',
  'Morocco': 'MA',
  'Tunisia': 'TN',
  'Libya': 'LY',
  'Egypt': 'EG',
  'France': 'FR',
  'Spain': 'ES',
  'Italy': 'IT',
  'Germany': 'DE',
  'Belgium': 'BE',
  'Netherlands': 'NL',
  'United Kingdom': 'GB',
  'Sweden': 'SE',
  'Other': 'XX',
};

// ── Generic message response ────────────────────────────────────────────────
// Used by: forgot-password, verify-email

class MessageResponse {
  const MessageResponse({required this.message});
  final String message;

  factory MessageResponse.fromJson(Map<String, dynamic> json) =>
      MessageResponse(message: json['message'] as String);
}
