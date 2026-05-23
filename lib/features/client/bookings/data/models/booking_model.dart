import 'package:tcm_transport/features/client/bookings/data/models/logistics_options_model.dart';
import 'package:tcm_transport/features/client/home/data/models/trip_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────

/// HOW the parcel gets from the CLIENT → to the PARTNER (departure end)
enum PickupMethod {
  scheduledPickup('Scheduled Pickup', 'Partner collects from your address', 15),
  clientDrop('Drop at Partner Location', 'You bring it to the partner', 0);

  const PickupMethod(this.label, this.subtitle, this.surcharge);
  final String label;
  final String subtitle;
  final double surcharge;

  String get priceLabel => surcharge == 0 ? 'Free' : '+€${surcharge.toInt()}';
}

/// HOW the parcel gets from the PARTNER → to the RECEIVER (destination end)
enum FinalDeliveryMethod {
  partnerDrop('Drop at Partner Location', 'Receiver picks up from partner', 0),
  homeDelivery('Home Delivery', "Delivered to receiver's address", 10),
  hubPickup('Hub Pickup', 'Drop at central hub, receiver collects', 0);

  const FinalDeliveryMethod(this.label, this.subtitle, this.surcharge);
  final String label;
  final String subtitle;
  final double surcharge;

  String get priceLabel => surcharge == 0 ? 'Free' : '+€${surcharge.toInt()}';
}

// Kept for backward compat with existing references
enum DeliveryMethod {
  scheduledPickup('Scheduled Pickup', "We'll collect from your location", 15),
  standard('Standard', 'Drop at partner location', 0),
  selfDrop('Self Drop (Hub)', 'Drop at our central hub', 0);

  const DeliveryMethod(this.label, this.subtitle, this.surcharge);
  final String label;
  final String subtitle;
  final double surcharge;

  String get priceLabel => surcharge == 0 ? 'Free' : '+€${surcharge.toInt()}';
}



// ─────────────────────────────────────────────────────────────────────────────
// Parcel — fully immutable so it plays well with Riverpod state
// ─────────────────────────────────────────────────────────────────────────────

class ParcelEntry {
  const ParcelEntry({
    required this.id,
    this.weightKg = 1.0,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.estimatedValue,
    this.description = '',
    this.tag1 = '',
    this.tag2 = '',
  });

  final String id;
  final double weightKg;
  final double? lengthCm;
  final double? widthCm;
  final double? heightCm;

  /// Declared shipment value (used for insurance & customs). Null = not provided.
  final double? estimatedValue;

  final String description;
  final String tag1;
  final String tag2;

  ParcelEntry copyWith({
    double? weightKg,
    double? lengthCm,
    double? widthCm,
    double? heightCm,
    double? estimatedValue,
    bool clearEstimatedValue = false,
    String? description,
    String? tag1,
    String? tag2,
  }) {
    return ParcelEntry(
      id: id,
      weightKg: weightKg ?? this.weightKg,
      lengthCm: lengthCm ?? this.lengthCm,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      estimatedValue: clearEstimatedValue
          ? null
          : (estimatedValue ?? this.estimatedValue),
      description: description ?? this.description,
      tag1: tag1 ?? this.tag1,
      tag2: tag2 ?? this.tag2,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip detail
// ─────────────────────────────────────────────────────────────────────────────

class TripDetailData {
  TripDetailData({
    required this.trip,
    required this.pickupStops,
    required this.deliveryStops,
    required this.pickupOptions,
    required this.deliveryOptions,
    required this.estimatedArrival,
    required this.transitDays,
    required this.partnerName,
    required this.partnerRating,
    required this.partnerTrips,
  });

  final TripModel trip;
  final List<String> pickupStops;
  final List<String> deliveryStops;
  final List<String> pickupOptions;
  final List<String> deliveryOptions;
  final DateTime estimatedArrival;
  final int transitDays;
  final String partnerName;
  final double partnerRating;
  final int partnerTrips;

  String get viaLabel {
    final intermediate = pickupStops.skip(1).toList();
    if (intermediate.isEmpty) return '';
    return 'via ${intermediate.join(' \u2022 ')}';
  }
}

TripDetailData mockDetailForTrip(TripModel trip) {
  final stops = <String>[trip.origin];
  if (trip.via != null) stops.add(trip.via!);

  return TripDetailData(
    trip: trip,
    pickupStops: stops,
    deliveryStops: [trip.destination],
    pickupOptions: ['Door-to-door', 'Warehouse pickup', 'Station drop-off'],
    deliveryOptions: ['Door-to-door', 'Warehouse delivery', 'Station pickup'],
    estimatedArrival: trip.departureDate.add(const Duration(days: 2)),
    transitDays: 2,
    partnerName: 'Ahmed Mansouri',
    partnerRating: 4.9,
    partnerTrips: 247,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Booking form state — fully immutable, NO const constructor
// (TripDetailData contains DateTime which cannot be const)
// ─────────────────────────────────────────────────────────────────────────────

class BookingFormState {
  BookingFormState({
    this.detail,
    this.pickupStop = '',
    this.deliveryStop = '',
    this.selectedReceiverId,
    this.selectedSenderAddressId,
    List<ParcelEntry>? parcels,
    this.parcelsConfirmed = false,
    this.selectedPickupOption,
    this.selectedPickupFee = 0,
    this.selectedDeliveryOption,
    this.selectedDeliveryFee = 0,
    this.selectedInsurancePlan,
    this.promoCode = '',
    this.isReceiverExpanded = true,
  }) : parcels = parcels ?? [];

  final TripDetailData? detail;
  final String pickupStop;
  final String deliveryStop;
  final String? selectedReceiverId;
  final String? selectedSenderAddressId;
  final List<ParcelEntry> parcels;

  /// True once the user taps "Done" to confirm parcels.
  final bool parcelsConfirmed;

  /// Selected option keys returned by the logistics-options API.
  final String? selectedPickupOption;

  /// Price of the selected pickup option (0 if free or not selected).
  final double selectedPickupFee;

  final String? selectedDeliveryOption;

  /// Price of the selected delivery option (0 if free or not selected).
  final double selectedDeliveryFee;

  /// Selected insurance plan from the API (null = no insurance).
  final InsurancePlan? selectedInsurancePlan;
  final String promoCode;
  final bool isReceiverExpanded;

  // ── Readiness helpers ────────────────────────────

  /// All three pre-conditions met → ready to call logistics-options API.
  bool get readyForOptionsApi =>
      parcelsConfirmed &&
      selectedReceiverId != null &&
      selectedSenderAddressId != null;

  /// All conditions met → "Continue to Payment" unlocked.
  bool get isReadyToReview =>
      readyForOptionsApi &&
      selectedPickupOption != null &&
      selectedDeliveryOption != null;

  // ── Computed pricing ─────────────────────────────

  double get pricePerKg => detail?.trip.pricePerKg ?? 0;

  double get subtotal {
    final trip = detail?.trip;
    if (trip == null) return 0;
    // Sum ALL parcels weight → find ONE bracket → totalWeight × pricePerKg
    final total = totalWeightKg;
    final ratePerKg = trip.priceForWeight(total);
    return total * ratePerKg;
  }

  /// insurancePrice = max(subtotal × rate / 100, minPremium) — or 0 if no plan selected.
  double get insuranceFee =>
      selectedInsurancePlan?.calculatePremium(subtotal) ?? 0;
  double get serviceFee => 5;
  double get total =>
      subtotal + insuranceFee + serviceFee + selectedPickupFee + selectedDeliveryFee;
  double get totalWeightKg => parcels.fold(0, (s, p) => s + p.weightKg);

  // selectedReceiver is resolved in the UI layer via recipientsProvider

  BookingFormState copyWith({
    TripDetailData? detail,
    String? pickupStop,
    String? deliveryStop,
    String? selectedReceiverId,
    bool clearReceiver = false,
    String? selectedSenderAddressId,
    bool clearSenderAddress = false,
    List<ParcelEntry>? parcels,
    bool? parcelsConfirmed,
    String? selectedPickupOption,
    double? selectedPickupFee,
    bool clearPickupOption = false,
    String? selectedDeliveryOption,
    double? selectedDeliveryFee,
    bool clearDeliveryOption = false,
    InsurancePlan? selectedInsurancePlan,
    bool clearInsurance = false,
    String? promoCode,
    bool? isReceiverExpanded,
  }) {
    return BookingFormState(
      detail: detail ?? this.detail,
      pickupStop: pickupStop ?? this.pickupStop,
      deliveryStop: deliveryStop ?? this.deliveryStop,
      selectedReceiverId: clearReceiver
          ? null
          : (selectedReceiverId ?? this.selectedReceiverId),
      selectedSenderAddressId: clearSenderAddress
          ? null
          : (selectedSenderAddressId ?? this.selectedSenderAddressId),
      parcels: parcels ?? List.from(this.parcels),
      parcelsConfirmed: parcelsConfirmed ?? this.parcelsConfirmed,
      selectedPickupOption: clearPickupOption
          ? null
          : (selectedPickupOption ?? this.selectedPickupOption),
      selectedPickupFee: clearPickupOption
          ? 0
          : (selectedPickupFee ?? this.selectedPickupFee),
      selectedDeliveryOption: clearDeliveryOption
          ? null
          : (selectedDeliveryOption ?? this.selectedDeliveryOption),
      selectedDeliveryFee: clearDeliveryOption
          ? 0
          : (selectedDeliveryFee ?? this.selectedDeliveryFee),
      selectedInsurancePlan: clearInsurance
          ? null
          : (selectedInsurancePlan ?? this.selectedInsurancePlan),
      promoCode: promoCode ?? this.promoCode,
      isReceiverExpanded: isReceiverExpanded ?? this.isReceiverExpanded,
    );
  }
}
