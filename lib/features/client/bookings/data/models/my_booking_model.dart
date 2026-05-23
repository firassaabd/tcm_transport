import 'package:tcm_transport/features/client/bookings/data/models/booking_list_model.dart';

// ── Trip snapshot (only fields needed for the list card) ──────────────────────

class MyBookingTrip {
  const MyBookingTrip({
    required this.id,
    required this.departureCity,
    required this.departureCountry,
    required this.arrivalCity,
    required this.arrivalCountry,
    required this.departureDate,
  });

  final String id;
  final String departureCity;
  final String departureCountry;
  final String arrivalCity;
  final String arrivalCountry;
  final DateTime departureDate;

  factory MyBookingTrip.fromJson(Map<String, dynamic> json) => MyBookingTrip(
    id: json['id'] as String? ?? '',
    departureCity: json['departureCity'] as String? ?? '',
    departureCountry: json['departureCountry'] as String? ?? '',
    arrivalCity: json['arrivalCity'] as String? ?? '',
    arrivalCountry: json['arrivalCountry'] as String? ?? '',
    departureDate:
        DateTime.tryParse(json['departureDate'] as String? ?? '') ??
        DateTime.now(),
  );
}

// ── Parcel snapshot ──────────────────────────────────────────────────────────

class MyBookingParcel {
  const MyBookingParcel({
    required this.id,
    required this.weightKg,
    this.estimatedValue,
    this.status,
  });

  final String id;
  final double weightKg;
  final double? estimatedValue;
  final String? status;

  factory MyBookingParcel.fromJson(Map<String, dynamic> json) => MyBookingParcel(
    id: json['id'] as String? ?? '',
    weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
    estimatedValue: double.tryParse(json['estimatedValue']?.toString() ?? ''),
    status: json['status'] as String?,
  );
}

// ── Main model ────────────────────────────────────────────────────────────────

class MyBookingItem {
  const MyBookingItem({
    required this.id,
    required this.totalPrice,
    required this.currency,
    required this.apiStatus,
    required this.groupCategory,
    required this.createdAt,
    required this.trip,
    required this.parcels,
    this.prepaidAmount = 0,
  });

  final String id;
  final double totalPrice;
  final String currency;

  /// Raw status from the API (e.g. "CREATED", "IN_TRANSIT"). Kept for
  /// future real-status mapping; the UI currently derives status from
  /// [groupCategory] only.
  final String apiStatus;

  /// One of "ACTIVE", "COMPLETED", "CANCELLED" — drives tab placement.
  final String groupCategory;

  final DateTime createdAt;
  final MyBookingTrip trip;
  final List<MyBookingParcel> parcels;

  /// Amount already paid by the client (minimum or full depending on choice).
  final double prepaidAmount;

  int get parcelCount => parcels.length;

  /// Short, display-friendly booking reference (first 8 hex chars of UUID).
  String get shortRef =>
      id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();

  /// Derived [BookingStatus] based on [groupCategory] (static mapping for now).
  BookingStatus get bookingStatus => _statusFromCategory(groupCategory);

  factory MyBookingItem.fromJson(Map<String, dynamic> json) {
    final tripJson = json['trip'] as Map<String, dynamic>?;
    final parcelsList =
        (json['parcels'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return MyBookingItem(
      id: json['id'] as String? ?? '',
      totalPrice:
          double.tryParse(json['totalPrice']?.toString() ?? '') ?? 0,
      currency: json['currency'] as String? ?? 'EUR',
      apiStatus: json['status'] as String? ?? '',
      groupCategory: json['groupCategory'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      trip: tripJson != null
          ? MyBookingTrip.fromJson(tripJson)
          : MyBookingTrip(
              id: '',
              departureCity: '',
              departureCountry: '',
              arrivalCity: '',
              arrivalCountry: '',
              departureDate: DateTime.now(),
            ),
      parcels: parcelsList.map(MyBookingParcel.fromJson).toList(),
      prepaidAmount:
          double.tryParse(json['prepaidAmount']?.toString() ?? '') ?? 0,
    );
  }

  /// Converts to the legacy [BookingDetail] expected by [BookingDetailPage]
  /// and the router's `extra` parameter.
  ///
  /// Fields not present in the list API response get sensible defaults so
  /// the detail page renders without crashing. Real detail data will be
  /// fetched in a future iteration.
  BookingDetail toBookingDetail() => BookingDetail(
    id: id,
    ref: shortRef,
    origin: trip.departureCity,
    destination: trip.arrivalCity,
    status: _statusFromCategory(groupCategory),
    bookedOn: createdAt,
    totalPaid: prepaidAmount > 0 ? prepaidAmount : totalPrice,
    paymentMode: PaymentMode.fullOnline,
    transactionId: id,
    parcels: parcels
        .map(
          (p) => BookedParcel(
            label: 'Parcel',
            category: 'General',
            weightKg: p.weightKg,
            declaredValue: p.estimatedValue ?? 0,
            cost: 0,
          ),
        )
        .toList(),
  );

  static BookingStatus _statusFromCategory(String category) =>
      switch (category.toUpperCase()) {
        'COMPLETED' => BookingStatus.delivered,
        'CANCELLED' => BookingStatus.cancelled,
        _ => BookingStatus.pending, // ACTIVE and unknown → pending
      };
}
