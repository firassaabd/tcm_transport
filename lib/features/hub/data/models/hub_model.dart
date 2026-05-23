// ─────────────────────────────────────────────────────────────────────────────
// Opening hours
// ─────────────────────────────────────────────────────────────────────────────

class HubOpeningHour {
  const HubOpeningHour({
    required this.id,
    required this.day,
    required this.openTime,
    required this.closeTime,
    required this.isClosed,
  });

  final String id;
  final String day;
  final String openTime;  // "HH:mm"
  final String closeTime; // "HH:mm"
  final bool isClosed;

  factory HubOpeningHour.fromJson(Map<String, dynamic> json) => HubOpeningHour(
        id: json['id'] as String? ?? '',
        day: json['day'] as String,
        openTime: json['openTime'] as String? ?? '00:00',
        closeTime: json['closeTime'] as String? ?? '00:00',
        isClosed: json['isClosed'] as bool? ?? false,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Capacity
// ─────────────────────────────────────────────────────────────────────────────

class HubCapacity {
  const HubCapacity({
    required this.maxParcelWeightKg,
    required this.maxParcelVolumeM3,
    required this.occupiedWeightKg,
    required this.occupiedVolumeM3,
    required this.availableWeightKg,
    required this.availableVolumeM3,
    required this.weightUtilizationPercent,
    required this.volumeUtilizationPercent,
    required this.usedCapacityPercent,
    required this.availableCapacityPercent,
    required this.isFull,
  });

  final double maxParcelWeightKg;
  final double maxParcelVolumeM3;
  final double occupiedWeightKg;
  final double occupiedVolumeM3;
  final double availableWeightKg;
  final double availableVolumeM3;
  final double weightUtilizationPercent;
  final double volumeUtilizationPercent;
  final double usedCapacityPercent;
  final double availableCapacityPercent;
  final bool isFull;

  static const empty = HubCapacity(
    maxParcelWeightKg: 0,
    maxParcelVolumeM3: 0,
    occupiedWeightKg: 0,
    occupiedVolumeM3: 0,
    availableWeightKg: 0,
    availableVolumeM3: 0,
    weightUtilizationPercent: 0,
    volumeUtilizationPercent: 0,
    usedCapacityPercent: 0,
    availableCapacityPercent: 100,
    isFull: false,
  );

  factory HubCapacity.fromJson(Map<String, dynamic> json) => HubCapacity(
        maxParcelWeightKg: (json['maxParcelWeightKg'] as num?)?.toDouble() ?? 0,
        maxParcelVolumeM3: (json['maxParcelVolumeM3'] as num?)?.toDouble() ?? 0,
        occupiedWeightKg: (json['occupiedWeightKg'] as num?)?.toDouble() ?? 0,
        occupiedVolumeM3: (json['occupiedVolumeM3'] as num?)?.toDouble() ?? 0,
        availableWeightKg: (json['availableWeightKg'] as num?)?.toDouble() ?? 0,
        availableVolumeM3: (json['availableVolumeM3'] as num?)?.toDouble() ?? 0,
        weightUtilizationPercent:
            (json['weightUtilizationPercent'] as num?)?.toDouble() ?? 0,
        volumeUtilizationPercent:
            (json['volumeUtilizationPercent'] as num?)?.toDouble() ?? 0,
        usedCapacityPercent:
            (json['usedCapacityPercent'] as num?)?.toDouble() ?? 0,
        availableCapacityPercent:
            (json['availableCapacityPercent'] as num?)?.toDouble() ?? 100,
        isFull: json['isFull'] as bool? ?? false,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Metrics
// ─────────────────────────────────────────────────────────────────────────────

class HubMetricPeriod {
  const HubMetricPeriod({required this.today, required this.month});
  final int today;
  final int month;

  static const empty = HubMetricPeriod(today: 0, month: 0);

  factory HubMetricPeriod.fromJson(Map<String, dynamic> json) =>
      HubMetricPeriod(
        today: (json['today'] as num?)?.toInt() ?? 0,
        month: (json['month'] as num?)?.toInt() ?? 0,
      );
}

class HubMetrics {
  const HubMetrics({required this.stored, required this.released});
  final HubMetricPeriod stored;
  final HubMetricPeriod released;

  static const empty = HubMetrics(
    stored: HubMetricPeriod.empty,
    released: HubMetricPeriod.empty,
  );

  factory HubMetrics.fromJson(Map<String, dynamic> json) => HubMetrics(
        stored: json['stored'] is Map
            ? HubMetricPeriod.fromJson(json['stored'] as Map<String, dynamic>)
            : HubMetricPeriod.empty,
        released: json['released'] is Map
            ? HubMetricPeriod.fromJson(
                json['released'] as Map<String, dynamic>)
            : HubMetricPeriod.empty,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Hub
// ─────────────────────────────────────────────────────────────────────────────

class HubModel {
  const HubModel({
    required this.id,
    required this.name,
    required this.country,
    required this.city,
    required this.address,
    required this.status,
    required this.managerId,
    required this.type,
    required this.openingHours,
    required this.capacity,
    required this.metrics,
  });

  final String id;
  final String name;
  final String country;
  final String city;
  final String address;
  final String status;    // "DRAFT" | "ACTIVE" | "SUSPENDED"
  final String managerId;
  final String type;
  final List<HubOpeningHour> openingHours;
  final HubCapacity capacity;
  final HubMetrics metrics;

  // Convenience proxies for backward-compatible access
  double get maxParcelWeightKg => capacity.maxParcelWeightKg;
  double get maxParcelVolumeM3 => capacity.maxParcelVolumeM3;
  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory HubModel.fromJson(Map<String, dynamic> json) => HubModel(
        id: json['id'] as String,
        name: json['name'] as String,
        country: json['country'] as String,
        city: json['city'] as String,
        address: json['address'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
        managerId: json['managerId'] as String,
        type: json['type'] as String? ?? 'FIRST_LAST_MILE',
        openingHours: (json['openingHours'] as List<dynamic>? ?? [])
            .map((e) => HubOpeningHour.fromJson(e as Map<String, dynamic>))
            .toList(),
        capacity: json['capacity'] is Map
            ? HubCapacity.fromJson(json['capacity'] as Map<String, dynamic>)
            : HubCapacity.empty,
        metrics: json['metrics'] is Map
            ? HubMetrics.fromJson(json['metrics'] as Map<String, dynamic>)
            : HubMetrics.empty,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// List response
// ─────────────────────────────────────────────────────────────────────────────

class HubListResponse {
  const HubListResponse({required this.count, required this.data});

  final int count;
  final List<HubModel> data;

  HubModel? get first => data.isNotEmpty ? data.first : null;

  factory HubListResponse.fromJson(Map<String, dynamic> json) =>
      HubListResponse(
        count: json['count'] as int,
        data: (json['data'] as List<dynamic>)
            .map((e) => HubModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
