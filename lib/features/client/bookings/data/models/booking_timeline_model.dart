import 'package:intl/intl.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_list_model.dart';

// ── Single event in the API timeline array ────────────────────────────────────

class BookingTimelineEvent {
  const BookingTimelineEvent({
    required this.code,
    required this.label,
    this.createdAt,
  });

  final String code;
  final String label;
  final DateTime? createdAt;

  factory BookingTimelineEvent.fromJson(Map<String, dynamic> json) =>
      BookingTimelineEvent(
        code: json['code'] as String? ?? '',
        label: json['label'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      );
}

// ── Full response ─────────────────────────────────────────────────────────────

class BookingTimelineResponse {
  const BookingTimelineResponse({
    required this.bookingId,
    required this.currentStatus,
    required this.paymentStatus,
    required this.events,
  });

  final String bookingId;
  final String currentStatus;
  final String paymentStatus;
  final List<BookingTimelineEvent> events;

  factory BookingTimelineResponse.fromJson(Map<String, dynamic> json) {
    final list =
        (json['timeline'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return BookingTimelineResponse(
      bookingId: json['bookingId'] as String? ?? '',
      currentStatus: json['currentStatus'] as String? ?? '',
      paymentStatus: json['paymentStatus'] as String? ?? '',
      events: list.map(BookingTimelineEvent.fromJson).toList(),
    );
  }

  // ── UI timeline mapping ──────────────────────────────────────────────────

  /// Maps backend event codes to the 5 fixed UI steps.
  ///
  /// Rules (per spec):
  ///   1. Booked       → done if CREATED present
  ///   2. Payment      → done if PARTIALLY_PAID or PAID_IN_FULL present
  ///                      label shows current payment phase
  ///   3. Picked Up    → done if PICKED_UP present (PICKUP_PENDING etc. ignored)
  ///   4. In Transit   → done if IN_TRANSIT present
  ///   5. Delivered    → done if DELIVERED present
  List<StatusEvent> toStatusEvents() {
    final fmt = DateFormat('MMM d, h:mm a');

    BookingTimelineEvent? find(String code) {
      for (final e in events) {
        if (e.code == code) return e;
      }
      return null;
    }

    String? fmtDate(DateTime? dt) =>
        dt == null ? null : fmt.format(dt.toLocal());

    // ── Step 1: Booked ────────────────────────────────────────────────────
    final createdEvent = find('CREATED');

    // ── Step 2: Payment ───────────────────────────────────────────────────
    final paidFullEvent = find('PAID_IN_FULL');
    final partialEvent = find('PARTIALLY_PAID');
    final unpaidEvent = find('UNPAID');

    final paymentDone = paidFullEvent != null || partialEvent != null;

    final String paymentLabel;
    final DateTime? paymentDate;
    if (paidFullEvent != null) {
      paymentLabel = 'Payment Confirmed';
      paymentDate = paidFullEvent.createdAt;
    } else if (partialEvent != null) {
      paymentLabel = 'Partially Paid';
      paymentDate = partialEvent.createdAt;
    } else {
      paymentLabel = 'Payment Pending';
      paymentDate = unpaidEvent?.createdAt;
    }

    // ── Step 3: Picked Up ─────────────────────────────────────────────────
    final pickedUpEvent = find('PICKED_UP');

    // ── Step 4: In Transit ────────────────────────────────────────────────
    final inTransitEvent = find('IN_TRANSIT');

    // ── Step 5: Delivered ─────────────────────────────────────────────────
    final deliveredEvent = find('DELIVERED');

    return [
      StatusEvent(
        label: 'Booked',
        timestamp: fmtDate(createdEvent?.createdAt),
        isDone: createdEvent != null,
      ),
      StatusEvent(
        label: paymentLabel,
        timestamp: fmtDate(paymentDate),
        isDone: paymentDone,
      ),
      StatusEvent(
        label: 'Picked Up',
        timestamp: fmtDate(pickedUpEvent?.createdAt),
        isDone: pickedUpEvent != null,
      ),
      StatusEvent(
        label: 'In Transit',
        timestamp: fmtDate(inTransitEvent?.createdAt),
        isDone: inTransitEvent != null,
      ),
      StatusEvent(
        label: 'Delivered',
        timestamp: fmtDate(deliveredEvent?.createdAt),
        isDone: deliveredEvent != null,
      ),
    ];
  }
}
