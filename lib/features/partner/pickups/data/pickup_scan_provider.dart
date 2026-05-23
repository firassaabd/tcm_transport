import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/core/network/error_interceptor.dart';
import 'package:tcm_transport/features/partner/pickups/data/models/pickup_model.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class PickupScanState {
  const PickupScanState({
    this.isLoading = false,
    this.pickup,
    this.errorMessage,
  });

  final bool isLoading;
  final PickupApiResponse? pickup;
  final String? errorMessage;
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class PickupScanNotifier extends Notifier<PickupScanState> {
  @override
  PickupScanState build() => const PickupScanState();

  void reset() => state = const PickupScanState();

  /// Full pickup flow:
  ///   1. POST /transporteur/pickups/scan  → get pickupId
  ///   2. GET  /transporteur/pickups/{id}  → get full pickup data
  ///
  /// Returns the [PickupApiResponse] on success, null on failure.
  Future<PickupApiResponse?> scan(String bookingId) async {
    state = const PickupScanState(isLoading: true);
    try {
      final dio = ref.read(dioClientProvider);

      // ── Step 1: create pickup session ────────────────────────────────────
      final sessionRes = await dio.post<Map<String, dynamic>>(
        '/transporteur/pickups/scan',
        data: {'bookingId': bookingId.trim()},
      );
      final pickupId = sessionRes.data!['id'] as String;

      // ── Step 2: fetch full pickup details ────────────────────────────────
      final detailRes = await dio.get<Map<String, dynamic>>(
        '/transporteur/pickups/$pickupId',
      );
      final pickup = PickupApiResponse.fromJson(detailRes.data!);

      state = PickupScanState(pickup: pickup);
      return pickup;
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response!.data['message'] as String?
              : null) ??
          e.message ??
          'Failed to load pickup. Please try again.';
      state = PickupScanState(errorMessage: msg);
      return null;
    } catch (e) {
      final msg = e is ApiException ? e.message : e.toString();
      state = PickupScanState(errorMessage: msg);
      return null;
    }
  }
}

final pickupScanProvider =
    NotifierProvider<PickupScanNotifier, PickupScanState>(
  PickupScanNotifier.new,
);
