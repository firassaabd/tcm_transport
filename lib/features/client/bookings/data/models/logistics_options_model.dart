import 'dart:math';

// ── Pickup option ──────────────────────────────────────────────────────────────

class PickupOption {
  const PickupOption({
    required this.option,
    required this.label,
    this.addressId,
    this.distanceKm,
    this.price,
    this.lat,
    this.lng,
  });

  final String option; // e.g. "STANDARD_HOME_PICKUP"
  final String label;
  final String? addressId;
  final double? distanceKm;
  final double? price;
  final double? lat;
  final double? lng;

  String get userLabel => switch (option) {
    'STANDARD_HOME_PICKUP' => 'Home Pickup',
    'SELF_DROPOFF_AT_TRANSPORTEUR_WAREHOUSE' => 'Drop at Warehouse',
    'SELF_DROPOFF_AT_TRANSPORTEUR_TRIPSTOP' => 'Drop at Trip Stop',
    'SELF_DROPOFF_AT_HUB' => 'Drop at Hub',
    _ => label,
  };

  String get subtitle => switch (option) {
    'STANDARD_HOME_PICKUP' => 'Courier comes to your address',
    'SELF_DROPOFF_AT_TRANSPORTEUR_WAREHOUSE' =>
      'You drop your parcel at the transporter warehouse',
    'SELF_DROPOFF_AT_TRANSPORTEUR_TRIPSTOP' =>
      'You drop your parcel at a temporary trip stop',
    'SELF_DROPOFF_AT_HUB' => 'You drop your parcel at a hub depot',
    'SELF_DROPOFF_AT_TRANSPORTEUR_LOCATION' =>
      'You bring your parcel directly to the transporter',
    _ => '',
  };

  bool get isFree =>
      (price == null || price == 0) &&
      (option == 'SELF_DROPOFF_AT_TRANSPORTEUR_WAREHOUSE' ||
          option == 'SELF_DROPOFF_AT_TRANSPORTEUR_TRIPSTOP' ||
          option == 'SELF_DROPOFF_AT_HUB');

  factory PickupOption.fromJson(Map<String, dynamic> json) => PickupOption(
    option: json['option'] as String? ?? '',
    label: json['label'] as String? ?? '',
    addressId: json['addressId'] as String?,
    distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    price: (json['price'] as num?)?.toDouble(),
    lat: (json['pickupLat'] as num?)?.toDouble(),
    lng: (json['pickupLng'] as num?)?.toDouble(),
  );

  static PickupOption get standard => const PickupOption(
    option: 'STANDARD_HOME_PICKUP',
    label: 'Standard Home Pickup',
  );

  /// Always-present default: client drops parcel at transporter location.
  static PickupOption get dropOffDefault => const PickupOption(
    option: 'SELF_DROPOFF_AT_TRANSPORTEUR_LOCATION',
    label: 'Drop-off to transporter',
    price: 0,
  );
}

// ── Delivery option ────────────────────────────────────────────────────────────

class DeliveryOption {
  const DeliveryOption({
    required this.option,
    required this.label,
    this.addressId,
    this.distanceKm,
    this.price,
    this.lat,
    this.lng,
  });

  final String option; // e.g. "HOME_DELIVERY"
  final String label;
  final String? addressId;
  final double? distanceKm;
  final double? price;
  final double? lat;
  final double? lng;

  String get userLabel => switch (option) {
    'HOME_DELIVERY' => 'Home Delivery',
    'HUB_PICKUP' => 'Hub Pickup',
    'SELF_PICKUP_AT_TRANSPORTEUR_WAREHOUSE' => 'Warehouse Pickup',
    'SELF_PICKUP_AT_TRANSPORTEUR_TRIPSTOP' => 'Trip Stop Pickup',
    _ => label,
  };

  String get subtitle => switch (option) {
    'HOME_DELIVERY' => "Delivered to the receiver's address",
    'HUB_PICKUP' => 'Receiver picks up from a hub',
    'SELF_PICKUP_AT_TRANSPORTEUR_WAREHOUSE' =>
      'Receiver picks up from transporter warehouse',
    'SELF_PICKUP_AT_TRANSPORTEUR_TRIPSTOP' =>
      'Receiver picks up from a temporary trip stop',
    'SELF_PICKUP_FROM_TRANSPORTEUR_LOCATION' =>
      'Receiver collects directly from the transporter',
    _ => '',
  };

  factory DeliveryOption.fromJson(Map<String, dynamic> json) => DeliveryOption(
    option: json['option'] as String? ?? '',
    label: json['label'] as String? ?? '',
    addressId: json['addressId'] as String?,
    distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    price: (json['price'] as num?)?.toDouble(),
    lat: (json['deliveryLat'] as num?)?.toDouble(),
    lng: (json['deliveryLng'] as num?)?.toDouble(),
  );

  /// Always-present default: recipient picks up directly at transporter location.
  static DeliveryOption get selfPickupDefault => const DeliveryOption(
    option: 'SELF_PICKUP_FROM_TRANSPORTEUR_LOCATION',
    label: 'Self pickup from transporter',
    price: 0,
  );
}

// ── Insurance plan (from GET /insurance/plans) ────────────────────────────────

class InsurancePlan {
  const InsurancePlan({
    required this.id,
    required this.name,
    required this.description,
    required this.percentageRate,
    required this.minPremium,
    required this.maxCoverage,
  });

  final String id;
  final String name;
  final String description;

  /// e.g. 2.0 means 2%
  final double percentageRate;

  /// Minimum premium floor (e.g. 3.0)
  final double minPremium;

  /// Maximum coverage ceiling (e.g. 500.0)
  final double maxCoverage;

  /// insurancePrice = max(shipmentValue × percentageRate / 100, minPremium)
  double calculatePremium(double shipmentValue) {
    final calculated = shipmentValue * percentageRate / 100;
    return max(calculated, minPremium);
  }

  factory InsurancePlan.fromJson(Map<String, dynamic> json) => InsurancePlan(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    percentageRate: (json['percentageRate'] as num?)?.toDouble() ?? 0,
    minPremium: double.tryParse(json['minPremium']?.toString() ?? '') ?? 0,
    maxCoverage: double.tryParse(json['maxCoverage']?.toString() ?? '') ?? 0,
  );
}

// ── Response wrapper ───────────────────────────────────────────────────────────

class LogisticsOptionsResult {
  const LogisticsOptionsResult({
    required this.pickupOptions,
    required this.deliveryOptions,
  });

  final List<PickupOption> pickupOptions;
  final List<DeliveryOption> deliveryOptions;

  factory LogisticsOptionsResult.fromJson(Map<String, dynamic> json) {
    final rawPickup =
        (json['pickupOptions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final rawDelivery =
        (json['deliveryOptions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return LogisticsOptionsResult(
      pickupOptions: rawPickup.map(PickupOption.fromJson).toList(),
      deliveryOptions: rawDelivery.map(DeliveryOption.fromJson).toList(),
    );
  }
}
