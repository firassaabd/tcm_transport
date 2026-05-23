// ── Pricing rule — one bracket from the API ───────────────────────────────────

class PricingRule {
  const PricingRule({
    required this.id,
    required this.minKg,
    required this.maxKg,
    required this.price,
  });

  final String id;
  final double minKg;
  final double maxKg;
  final double price; // flat rate for this bracket

  factory PricingRule.fromJson(Map<String, dynamic> json) => PricingRule(
    id: json['id'] as String? ?? '',
    minKg: TripModel._toDouble(json['minKg']),
    maxKg: TripModel._toDouble(json['maxKg']),
    price: TripModel._toDouble(json['price']),
  );
}

// ── Trip ──────────────────────────────────────────────────────────────────────

class TripModel {
  const TripModel({
    required this.id,
    required this.origin,
    required this.destination,
    this.via,
    this.stops = const [],
    required this.departureDate,
    required this.arrivalDate,
    required this.capacityKg,
    required this.pricePerKg,
    this.pricingRules = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.currency = 'EUR',
    this.transporteurId,
    this.transporteurEmail,
    this.transporteurFirstName,
    this.transporteurLastName,
    this.transporteurAvatar,
    this.transporteurRating = 0.0,
    this.transporteurTotalRatings = 0,
    this.transporteurTripsDone = 0,
  });

  final String id;
  final String origin;
  final String destination;

  /// First intermediate stop city — shown as the via badge label
  final String? via;

  /// All intermediate stop city names in order
  final List<String> stops;

  final DateTime departureDate;
  final DateTime arrivalDate;
  final double capacityKg;

  /// Lowest price from pricingRules, or 0 if no rules defined
  final double pricePerKg;

  /// Full pricing rules from the API — used for bracket-based cost calculation
  final List<PricingRule> pricingRules;

  final double rating;
  final int reviewCount;
  final String currency;
  final String? transporteurId;
  final String? transporteurEmail;
  final String? transporteurFirstName;
  final String? transporteurLastName;
  final String? transporteurAvatar;
  final double transporteurRating;
  final int transporteurTotalRatings;
  final int transporteurTripsDone;

  /// Full name of the transporteur, e.g. "Karim Mansouri"
  String get transporteurName {
    final first = transporteurFirstName ?? '';
    final last = transporteurLastName ?? '';
    final full = '$first $last'.trim();
    return full.isEmpty ? 'Unknown Partner' : full;
  }

  /// Returns the flat price for the given weight by finding the matching bracket.
  /// Falls back to [pricePerKg] if no bracket matches.
  double priceForWeight(double weightKg) {
    for (final rule in pricingRules) {
      if (weightKg >= rule.minKg && weightKg <= rule.maxKg) {
        return rule.price;
      }
    }
    // weight exceeds all brackets → use the last rule's price if available
    if (pricingRules.isNotEmpty) return pricingRules.last.price;
    return pricePerKg;
  }

  String get currencySymbol => switch (currency) {
    'EUR' => '€',
    'USD' => '\$',
    'GBP' => '£',
    _ => currency,
  };

  /// All cities client can drop off/pick up at (origin + stops + destination)
  List<String> get allStops => [origin, ...stops, destination];

  factory TripModel.fromJson(Map<String, dynamic> json) {
    // pricingRules → parse full list + derive starting (lowest) price
    final rawRules =
        (json['pricingRules'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final pricingRules = rawRules.map(PricingRule.fromJson).toList();
    double pricePerKg = 0;
    if (pricingRules.isNotEmpty) {
      pricePerKg = pricingRules
          .map((r) => r.price)
          .reduce((a, b) => a < b ? a : b);
    }

    // stops → extract city names in order
    final stopList =
        (json['stops'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final stopNames = stopList
        .map((s) => _titleCase(s['city'] as String? ?? ''))
        .where((s) => s.isNotEmpty)
        .toList();

    final transporteur = json['transporteur'] as Map<String, dynamic>?;

    return TripModel(
      id: json['id'] as String,
      origin: _titleCase(json['departureCity'] as String? ?? ''),
      destination: _titleCase(json['arrivalCity'] as String? ?? ''),
      via: stopNames.isNotEmpty ? stopNames.first : null,
      stops: stopNames,
      departureDate: DateTime.parse(json['departureDate'] as String),
      arrivalDate: DateTime.parse(json['arrivalDate'] as String),
      capacityKg: _toDouble(json['capacityKg']),
      pricePerKg: pricePerKg,
      pricingRules: pricingRules,
      currency: json['currency'] as String? ?? 'EUR',
      transporteurId: transporteur?['id'] as String?,
      transporteurEmail: transporteur?['email'] as String?,
      transporteurFirstName: transporteur?['firstName'] as String?,
      transporteurLastName: transporteur?['lastName'] as String?,
      transporteurAvatar: transporteur?['avatar'] as String?,
      transporteurRating: _toDouble(transporteur?['rating']),
      transporteurTotalRatings:
          (transporteur?['totalRatings'] as num?)?.toInt() ?? 0,
      transporteurTripsDone:
          (transporteur?['numberOfTripsDone'] as num?)?.toInt() ?? 0,
    );
  }

  /// Safely parse a value that may come as num or String from the API.
  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  static String _titleCase(String s) {
    if (s.isEmpty) return s;
    return s
        .split(' ')
        .map(
          (w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase(),
        )
        .join(' ');
  }
}
