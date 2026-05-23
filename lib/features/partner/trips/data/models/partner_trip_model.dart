import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Trip status
// ─────────────────────────────────────────────────────────────────────────────

enum TripStatus {
  draft,
  active,
  inactive;

  String get label => switch (this) {
    TripStatus.draft => 'Draft',
    TripStatus.active => 'Active',
    TripStatus.inactive => 'Inactive',
  };

  Color get color => switch (this) {
    TripStatus.draft => const Color(0xFFF59E0B),
    TripStatus.active => const Color(0xFF10B981),
    TripStatus.inactive => const Color(0xFF94A3B8),
  };

  Color get bgColor => switch (this) {
    TripStatus.draft => const Color(0xFFFEF3C7),
    TripStatus.active => const Color(0xFFD1FAE5),
    TripStatus.inactive => const Color(0xFFF1F5F9),
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip stop — attached after trip creation (POST /trips/{id}/stops or similar)
// ─────────────────────────────────────────────────────────────────────────────

class TripStop {
  TripStop({
    required this.id,
    this.name = '',
    this.address = '',
    this.country,
    this.allowPickup = true,
    this.allowDropoff = true,
    required this.order,
    this.openDate,
    this.openTime,
    this.closeTime,
  });

  final String id;
  String name;
  String address;

  /// ISO 3166-1 alpha-2 country code, e.g. 'FR', 'TN'.
  String? country;

  bool allowPickup;
  bool allowDropoff;
  int order;

  /// 'YYYY-MM-DD' — date this stop is open for pickup/dropoff.
  String? openDate;

  /// 'HH:mm' — opening time at this stop.
  String? openTime;

  /// 'HH:mm' — closing time at this stop.
  String? closeTime;

  /// True when the stop was created locally and not yet saved to the server.
  bool get isNew => id.startsWith('ts_');

  TripStop copyWith({
    String? name,
    String? address,
    String? country,
    bool? allowPickup,
    bool? allowDropoff,
    int? order,
    String? openDate,
    String? openTime,
    String? closeTime,
  }) => TripStop(
    id: id,
    name: name ?? this.name,
    address: address ?? this.address,
    country: country ?? this.country,
    allowPickup: allowPickup ?? this.allowPickup,
    allowDropoff: allowDropoff ?? this.allowDropoff,
    order: order ?? this.order,
    openDate: openDate ?? this.openDate,
    openTime: openTime ?? this.openTime,
    closeTime: closeTime ?? this.closeTime,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Price range
// ─────────────────────────────────────────────────────────────────────────────

class PriceRange {
  PriceRange({
    required this.id,
    this.minKg = 0,
    this.maxKg = 0,
    this.pricePerKg = 0,
  });

  final String id;
  double minKg;
  double maxKg;
  double pricePerKg;

  PriceRange copyWith({double? minKg, double? maxKg, double? pricePerKg}) =>
      PriceRange(
        id: id,
        minKg: minKg ?? this.minKg,
        maxKg: maxKg ?? this.maxKg,
        pricePerKg: pricePerKg ?? this.pricePerKg,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Partner trip
// ─────────────────────────────────────────────────────────────────────────────

class PartnerTrip {
  const PartnerTrip({
    required this.id,
    required this.origin,
    required this.destination,
    required this.departureDate,
    required this.totalCapacityKg,
    required this.usedCapacityKg,
    required this.totalCapacityM3,
    required this.shipmentCount,
    required this.priceRanges,
    this.stops = const [],
    this.fullStops = const [],
    this.status = TripStatus.draft,
    this.minKgPerBooking = 0,
    this.maxKgPerBooking = 0,
    this.pickupExtraFee = 0,
    this.homeDeliveryExtraFee = 0,
    this.departureCountry = '',
    this.arrivalCountry = '',
    this.arrivalDate,
  });

  final String id;
  final String origin;
  final String destination;
  final DateTime departureDate;
  final DateTime? arrivalDate;
  final String departureCountry;
  final String arrivalCountry;
  final double totalCapacityKg;
  final double usedCapacityKg;
  final double totalCapacityM3;
  final int shipmentCount;
  final List<PriceRange> priceRanges;

  /// City-name strings used for display badges in My Trips.
  final List<String> stops;

  /// Full stop objects with all fields — used for editing in Manage Trip.
  final List<TripStop> fullStops;

  final TripStatus status;
  final double minKgPerBooking;
  final double maxKgPerBooking;
  final double pickupExtraFee;
  final double homeDeliveryExtraFee;

  double get fillPercent =>
      totalCapacityKg == 0 ? 0 : usedCapacityKg / totalCapacityKg;
  int get fillPercentInt => (fillPercent * 100).round();

  Color get barColor {
    if (fillPercent >= 0.75) return const Color(0xFF10B981);
    if (fillPercent >= 0.40) return const Color(0xFFF59E0B);
    return const Color(0xFF2563EB);
  }

  /// Creates a draft copy — new ID, date +7 days, zero shipments
  PartnerTrip copyAsDraft() => PartnerTrip(
    id: 'pt_copy_${DateTime.now().millisecondsSinceEpoch}',
    origin: origin,
    destination: destination,
    departureDate: departureDate.add(const Duration(days: 7)),
    arrivalDate: arrivalDate?.add(const Duration(days: 7)),
    departureCountry: departureCountry,
    arrivalCountry: arrivalCountry,
    totalCapacityKg: totalCapacityKg,
    usedCapacityKg: 0,
    totalCapacityM3: totalCapacityM3,
    shipmentCount: 0,
    stops: List.from(stops),
    fullStops: const [],
    status: TripStatus.draft,
    priceRanges: priceRanges
        .map(
          (r) => PriceRange(
            id: 'r_${DateTime.now().millisecondsSinceEpoch}_${r.id}',
            minKg: r.minKg,
            maxKg: r.maxKg,
            pricePerKg: r.pricePerKg,
          ),
        )
        .toList(),
    minKgPerBooking: minKgPerBooking,
    maxKgPerBooking: maxKgPerBooking,
    pickupExtraFee: pickupExtraFee,
    homeDeliveryExtraFee: homeDeliveryExtraFee,
  );

  PartnerTrip withStatus(TripStatus s) => PartnerTrip(
    id: id,
    origin: origin,
    destination: "Tunis",
    departureDate: departureDate,
    arrivalDate: arrivalDate,
    departureCountry: departureCountry,
    arrivalCountry: arrivalCountry,
    totalCapacityKg: totalCapacityKg,
    usedCapacityKg: usedCapacityKg,
    totalCapacityM3: totalCapacityM3,
    shipmentCount: shipmentCount,
    stops: stops,
    fullStops: fullStops,
    status: s,
    priceRanges: priceRanges,
    minKgPerBooking: minKgPerBooking,
    maxKgPerBooking: maxKgPerBooking,
    pickupExtraFee: pickupExtraFee,
    homeDeliveryExtraFee: homeDeliveryExtraFee,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────────────────────────

final kMockPartnerTrips = <PartnerTrip>[
  PartnerTrip(
    id: 'pt1',
    origin: 'Paris',
    destination: 'Tunis',
    departureDate: DateTime(2026, 3, 2),
    totalCapacityKg: 150,
    usedCapacityKg: 85,
    totalCapacityM3: 2.0,
    shipmentCount: 12,
    stops: ['Lyon', 'Marseille'],
    status: TripStatus.active,
    priceRanges: [
      PriceRange(id: 'r1', minKg: 0, maxKg: 5, pricePerKg: 5),
      PriceRange(id: 'r2', minKg: 5, maxKg: 10, pricePerKg: 4),
      PriceRange(id: 'r3', minKg: 10, maxKg: 20, pricePerKg: 3),
    ],
    minKgPerBooking: 1,
    maxKgPerBooking: 30,
    pickupExtraFee: 15,
    homeDeliveryExtraFee: 10,
  ),
  PartnerTrip(
    id: 'pt2',
    origin: 'Lyon',
    destination: 'Algiers',
    departureDate: DateTime(2026, 3, 5),
    totalCapacityKg: 150,
    usedCapacityKg: 120,
    totalCapacityM3: 2.0,
    shipmentCount: 18,
    stops: ['Marseille'],
    status: TripStatus.active,
    priceRanges: [
      PriceRange(id: 'r1', minKg: 0, maxKg: 10, pricePerKg: 4.5),
      PriceRange(id: 'r2', minKg: 10, maxKg: 30, pricePerKg: 3.5),
    ],
    minKgPerBooking: 2,
    maxKgPerBooking: 40,
    pickupExtraFee: 12,
    homeDeliveryExtraFee: 8,
  ),
  PartnerTrip(
    id: 'pt3',
    origin: 'Marseille',
    destination: 'Casablanca',
    departureDate: DateTime(2026, 3, 8),
    totalCapacityKg: 150,
    usedCapacityKg: 45,
    totalCapacityM3: 2.0,
    shipmentCount: 7,
    stops: [],
    status: TripStatus.inactive,
    priceRanges: [PriceRange(id: 'r1', minKg: 0, maxKg: 15, pricePerKg: 5)],
    minKgPerBooking: 1,
    maxKgPerBooking: 50,
  ),
  PartnerTrip(
    id: 'pt4',
    origin: 'Paris',
    destination: 'Rabat',
    departureDate: DateTime(2026, 3, 12),
    totalCapacityKg: 150,
    usedCapacityKg: 0,
    totalCapacityM3: 2.0,
    shipmentCount: 0,
    stops: ['Bordeaux'],
    status: TripStatus.draft,
    priceRanges: [
      PriceRange(id: 'r1', minKg: 0, maxKg: 10, pricePerKg: 5),
      PriceRange(id: 'r2', minKg: 10, maxKg: 30, pricePerKg: 4),
    ],
    minKgPerBooking: 1,
    maxKgPerBooking: 30,
    pickupExtraFee: 15,
    homeDeliveryExtraFee: 10,
  ),
  PartnerTrip(
    id: 'pt5',
    origin: 'Barcelona',
    destination: 'Tangier',
    departureDate: DateTime(2026, 3, 15),
    totalCapacityKg: 120,
    usedCapacityKg: 0,
    totalCapacityM3: 1.5,
    shipmentCount: 0,
    stops: [],
    status: TripStatus.draft,
    priceRanges: [PriceRange(id: 'r1', minKg: 0, maxKg: 20, pricePerKg: 4.5)],
    minKgPerBooking: 2,
    maxKgPerBooking: 40,
  ),
];

const kCities = [
  'Paris',
  'Lyon',
  'Marseille',
  'Bordeaux',
  'Nice',
  'Barcelona',
  'Madrid',
  'Rome',
  'Berlin',
  'Amsterdam',
  'Brussels',
  'London',
  'Stockholm',
  'Vienna',
  'Tunis',
  'Algiers',
  'Casablanca',
  'Rabat',
  'Tangier',
  'Cairo',
  'Tripoli',
  'Oran',
  'Annaba',
];
