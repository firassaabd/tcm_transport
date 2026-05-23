import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_timeline_model.dart';
import 'package:tcm_transport/features/client/bookings/data/payment_provider.dart';

// ── API ───────────────────────────────────────────────────────────────────────

class BookingDetailApi {
  const BookingDetailApi(this._dio);
  final Dio _dio;

  Future<BookingTimelineResponse> fetchTimeline(String bookingId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/bookings/$bookingId/timeline',
    );
    return BookingTimelineResponse.fromJson(response.data!);
  }
}

final _bookingDetailApiProvider = Provider<BookingDetailApi>(
  (ref) => BookingDetailApi(ref.watch(dioClientProvider)),
);

// Internal payment API — reused from payment_provider but scoped here
// to avoid exposing the private provider across files.
final _detailPaymentApiProvider = Provider<PaymentApi>(
  (ref) => PaymentApi(ref.watch(dioClientProvider)),
);

// ── Combined result ───────────────────────────────────────────────────────────

class BookingDetailData {
  const BookingDetailData({
    required this.timeline,
    required this.summary,
  });

  final BookingTimelineResponse timeline;
  final PaymentSummary summary;
}

// ── Provider (family — keyed by bookingId) ────────────────────────────────────
//
// Using FutureProvider.family:
//   • Fetches timeline + payment summary in parallel
//   • Auto-cached per bookingId while the provider is alive
//   • Exposes AsyncValue<BookingDetailData> — the UI uses .when() for states
//   • Re-fetch via ref.invalidate(bookingDetailProvider(bookingId))

final bookingDetailProvider =
    FutureProvider.family<BookingDetailData, String>((ref, bookingId) async {
  final timelineApi = ref.read(_bookingDetailApiProvider);
  final paymentApi = ref.read(_detailPaymentApiProvider);

  // Parallel fetch
  final results = await Future.wait([
    timelineApi.fetchTimeline(bookingId),
    paymentApi.getSummary(bookingId),
  ]);

  return BookingDetailData(
    timeline: results[0] as BookingTimelineResponse,
    summary: results[1] as PaymentSummary,
  );
});
