import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Booking status
// ─────────────────────────────────────────────────────────────────────────────

enum BookingStatus {
  pending,
  pickedUp,
  inTransit,
  delivered,
  cancelled;

  String get label => switch (this) {
    BookingStatus.pending => 'Pending',
    BookingStatus.pickedUp => 'Picked Up',
    BookingStatus.inTransit => 'In Transit',
    BookingStatus.delivered => 'Delivered',
    BookingStatus.cancelled => 'Cancelled',
  };

  Color get color => switch (this) {
    BookingStatus.pending => const Color(0xFFF59E0B),
    BookingStatus.pickedUp => const Color(0xFF2563EB),
    BookingStatus.inTransit => const Color(0xFF2563EB),
    BookingStatus.delivered => const Color(0xFF10B981),
    BookingStatus.cancelled => const Color(0xFFEF4444),
  };

  Color get bgColor => switch (this) {
    BookingStatus.pending => const Color(0xFFFEF3C7),
    BookingStatus.pickedUp => const Color(0xFFDBEAFE),
    BookingStatus.inTransit => const Color(0xFFDBEAFE),
    BookingStatus.delivered => const Color(0xFFD1FAE5),
    BookingStatus.cancelled => const Color(0xFFFEE2E2),
  };

  /// Which tab this booking belongs to
  BookingTab get tab => switch (this) {
    BookingStatus.pending => BookingTab.active,
    BookingStatus.pickedUp => BookingTab.active,
    BookingStatus.inTransit => BookingTab.active,
    BookingStatus.delivered => BookingTab.completed,
    BookingStatus.cancelled => BookingTab.cancelled,
  };
}

enum BookingTab { active, completed, cancelled }

// ─────────────────────────────────────────────────────────────────────────────
// Payment mode — how the user chose to pay
// ─────────────────────────────────────────────────────────────────────────────

enum PaymentMode {
  /// Full amount paid via Stripe
  fullOnline,

  /// Minimum app fee paid online; rest paid cash to delivery partner
  minimumOnline,
}

// ─────────────────────────────────────────────────────────────────────────────
// Parcel summary item (for detail page)
// ─────────────────────────────────────────────────────────────────────────────

class BookedParcel {
  const BookedParcel({
    required this.label,
    required this.category,
    required this.weightKg,
    required this.declaredValue,
    required this.cost,
  });

  final String label;
  final String category;
  final double weightKg;
  final double declaredValue;
  final double cost;
}

// ─────────────────────────────────────────────────────────────────────────────
// Timeline event
// ─────────────────────────────────────────────────────────────────────────────

class StatusEvent {
  const StatusEvent({required this.label, this.timestamp, this.isDone = false});

  final String label;
  final String? timestamp; // null = not yet reached
  final bool isDone;
}

// ─────────────────────────────────────────────────────────────────────────────
// Full booking model
// ─────────────────────────────────────────────────────────────────────────────

class BookingDetail {
  const BookingDetail({
    required this.id,
    required this.ref,
    required this.origin,
    required this.destination,
    required this.status,
    required this.bookedOn,
    required this.parcels,
    required this.totalPaid,
    required this.paymentMode,
    required this.transactionId,
    this.cardLastFour,
    this.cardBrand = 'Visa',
    this.minimumPaid = 30,
    this.remainingToCashPay,
  });

  final String id;
  final String ref;
  final String origin;
  final String destination;
  final BookingStatus status;
  final DateTime bookedOn;
  final List<BookedParcel> parcels;
  final double totalPaid;
  final PaymentMode paymentMode;
  final String transactionId;

  // Online payment fields
  final String? cardLastFour;
  final String cardBrand;

  // Minimum payment fields
  final double minimumPaid;
  final double? remainingToCashPay;

  int get parcelCount => parcels.length;
  double get totalWeight => parcels.fold(0, (s, p) => s + p.weightKg);
  double get totalValue => parcels.fold(0, (s, p) => s + p.declaredValue);

  /// Timeline events derived from current status
  List<StatusEvent> get timeline => [
    StatusEvent(label: 'Booked', timestamp: 'Feb 25, 10:30 AM', isDone: true),
    StatusEvent(
      label: 'Payment Confirmed',
      timestamp: 'Feb 25, 10:31 AM',
      isDone: status != BookingStatus.pending,
    ),
    StatusEvent(
      label: 'Picked Up',
      timestamp:
          status == BookingStatus.pickedUp ||
              status == BookingStatus.inTransit ||
              status == BookingStatus.delivered
          ? 'Feb 25, 2:45 PM'
          : null,
      isDone:
          status == BookingStatus.pickedUp ||
          status == BookingStatus.inTransit ||
          status == BookingStatus.delivered,
    ),
    StatusEvent(
      label: 'In Transit',
      timestamp:
          status == BookingStatus.inTransit || status == BookingStatus.delivered
          ? 'Feb 25, 6:20 PM'
          : null,
      isDone:
          status == BookingStatus.inTransit ||
          status == BookingStatus.delivered,
    ),
    StatusEvent(
      label: 'Delivered',
      timestamp: status == BookingStatus.delivered ? 'Feb 27, 2:10 PM' : null,
      isDone: status == BookingStatus.delivered,
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock dataset — matches all 3 tabs in Figma
// ─────────────────────────────────────────────────────────────────────────────

final kMockBookings = <BookingDetail>[
  // ── Active ──────────────────────────────────
  BookingDetail(
    id: 'b1',
    ref: 'SHP-2026-0225-4782',
    origin: 'Paris',
    destination: 'Tunis',
    status: BookingStatus.inTransit,
    bookedOn: DateTime(2026, 2, 25),
    totalPaid: 1055,
    paymentMode: PaymentMode.fullOnline,
    transactionId: 'txn_1PQt3K2eZvKYlo2C9Mi8z0p',
    cardLastFour: '4242',
    cardBrand: 'Visa',
    parcels: const [
      BookedParcel(
        label: 'Parcel 1',
        category: 'Electronics',
        weightKg: 15,
        declaredValue: 450,
        cost: 225,
      ),
      BookedParcel(
        label: 'Parcel 2',
        category: 'Clothing',
        weightKg: 25,
        declaredValue: 800,
        cost: 375,
      ),
      BookedParcel(
        label: 'Parcel 3',
        category: 'Books & Documents',
        weightKg: 35,
        declaredValue: 1200,
        cost: 455,
      ),
    ],
  ),
  BookingDetail(
    id: 'b2',
    ref: 'SHP-2026-0223-3421',
    origin: 'Madrid',
    destination: 'Casablanca',
    status: BookingStatus.pickedUp,
    bookedOn: DateTime(2026, 2, 23),
    totalPaid: 760,
    paymentMode: PaymentMode.minimumOnline,
    transactionId: 'txn_2KRt5L3fAvMZmo3D8Nj9y1q',
    cardLastFour: '5678',
    cardBrand: 'Mastercard',
    minimumPaid: 30,
    remainingToCashPay: 730,
    parcels: const [
      BookedParcel(
        label: 'Parcel 1',
        category: 'Clothing',
        weightKg: 10,
        declaredValue: 300,
        cost: 380,
      ),
      BookedParcel(
        label: 'Parcel 2',
        category: 'Food & Spices',
        weightKg: 10,
        declaredValue: 200,
        cost: 380,
      ),
    ],
  ),
  BookingDetail(
    id: 'b3',
    ref: 'SHP-2026-0224-5633',
    origin: 'Lyon',
    destination: 'Rabat',
    status: BookingStatus.pending,
    bookedOn: DateTime(2026, 2, 24),
    totalPaid: 480,
    paymentMode: PaymentMode.minimumOnline,
    transactionId: 'txn_3JSs4M4gBvNAno4E9Ok0z2r',
    cardLastFour: '1111',
    cardBrand: 'Visa',
    minimumPaid: 30,
    remainingToCashPay: 450,
    parcels: const [
      BookedParcel(
        label: 'Parcel 1',
        category: 'Personal Items',
        weightKg: 10,
        declaredValue: 500,
        cost: 480,
      ),
    ],
  ),

  // ── Completed ────────────────────────────────
  BookingDetail(
    id: 'b4',
    ref: 'SHP-2026-0218-2157',
    origin: 'Barcelona',
    destination: 'Tangier',
    status: BookingStatus.delivered,
    bookedOn: DateTime(2026, 2, 18),
    totalPaid: 1400,
    paymentMode: PaymentMode.fullOnline,
    transactionId: 'txn_4HRr6N5hCwOBop5F0Pl1a3s',
    cardLastFour: '9876',
    cardBrand: 'Visa',
    parcels: const [
      BookedParcel(
        label: 'Parcel 1',
        category: 'Electronics',
        weightKg: 10,
        declaredValue: 500,
        cost: 350,
      ),
      BookedParcel(
        label: 'Parcel 2',
        category: 'Clothing',
        weightKg: 10,
        declaredValue: 300,
        cost: 350,
      ),
      BookedParcel(
        label: 'Parcel 3',
        category: 'Books',
        weightKg: 10,
        declaredValue: 200,
        cost: 350,
      ),
      BookedParcel(
        label: 'Parcel 4',
        category: 'Food',
        weightKg: 10,
        declaredValue: 150,
        cost: 350,
      ),
    ],
  ),
  BookingDetail(
    id: 'b5',
    ref: 'SHP-2026-0215-8794',
    origin: 'Marseille',
    destination: 'Algiers',
    status: BookingStatus.delivered,
    bookedOn: DateTime(2026, 2, 15),
    totalPaid: 840,
    paymentMode: PaymentMode.fullOnline,
    transactionId: 'txn_5GQq7O6iDxPCpq6G1Qm2b4t',
    cardLastFour: '3333',
    cardBrand: 'Mastercard',
    parcels: const [
      BookedParcel(
        label: 'Parcel 1',
        category: 'Clothing',
        weightKg: 10,
        declaredValue: 400,
        cost: 420,
      ),
      BookedParcel(
        label: 'Parcel 2',
        category: 'Electronics',
        weightKg: 10,
        declaredValue: 600,
        cost: 420,
      ),
    ],
  ),

  // ── Cancelled ────────────────────────────────
  BookingDetail(
    id: 'b6',
    ref: 'SHP-2026-0220-9342',
    origin: 'Rome',
    destination: 'Cairo',
    status: BookingStatus.cancelled,
    bookedOn: DateTime(2026, 2, 20),
    totalPaid: 680,
    paymentMode: PaymentMode.fullOnline,
    transactionId: 'txn_6FPp8P7jEyQDqr7H2Rn3c5u',
    cardLastFour: '7777',
    cardBrand: 'Visa',
    parcels: const [
      BookedParcel(
        label: 'Parcel 1',
        category: 'Documents',
        weightKg: 5,
        declaredValue: 100,
        cost: 680,
      ),
    ],
  ),
];
