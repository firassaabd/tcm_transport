import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Model
// ─────────────────────────────────────────────────────────────────────────────

class RemainingPickup {
  const RemainingPickup({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.pickupOption,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String pickupOption;

  String get fullName => '$firstName $lastName'.trim();
}

// ─────────────────────────────────────────────────────────────────────────────
// State — per-tripId cache to avoid redundant API calls
// ─────────────────────────────────────────────────────────────────────────────

class RemainingPickupsState {
  const RemainingPickupsState({
    this.countByTripId = const {},
    this.listByTripId = const {},
    this.loadingTripIds = const {},
    this.error,
  });

  final Map<String, int> countByTripId;
  final Map<String, List<RemainingPickup>> listByTripId;
  final Set<String> loadingTripIds;
  final String? error;

  bool isLoadingFor(String tripId) => loadingTripIds.contains(tripId);
  bool isCachedFor(String tripId) => listByTripId.containsKey(tripId);
  int countFor(String tripId) => countByTripId[tripId] ?? 0;
  List<RemainingPickup> listFor(String tripId) =>
      listByTripId[tripId] ?? const [];

  RemainingPickupsState copyWith({
    Map<String, int>? countByTripId,
    Map<String, List<RemainingPickup>>? listByTripId,
    Set<String>? loadingTripIds,
    String? error,
    bool clearError = false,
  }) => RemainingPickupsState(
    countByTripId: countByTripId ?? this.countByTripId,
    listByTripId: listByTripId ?? this.listByTripId,
    loadingTripIds: loadingTripIds ?? this.loadingTripIds,
    error: clearError ? null : (error ?? this.error),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────────────────────────

final remainingPickupsControllerProvider =
    NotifierProvider<RemainingPickupsController, RemainingPickupsState>(
  RemainingPickupsController.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Controller
// ─────────────────────────────────────────────────────────────────────────────

class RemainingPickupsController extends Notifier<RemainingPickupsState> {
  @override
  RemainingPickupsState build() => const RemainingPickupsState();

  /// Fetches remaining pickups for [tripId]. No-ops if already cached or
  /// a request for this trip is already in flight.
  Future<void> fetchRemainingPickups(String tripId) async {
    if (state.isCachedFor(tripId) || state.isLoadingFor(tripId)) return;

    state = state.copyWith(
      loadingTripIds: {...state.loadingTripIds, tripId},
      clearError: true,
    );

    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.get(
        '/transporteur/trips/$tripId/remaining-pickups',
      );

      final data = response.data;
      final int count;
      final List<dynamic> rawList;

      if (data is Map) {
        count = (data['remainingPickupsCount'] as num?)?.toInt() ?? 0;
        rawList = (data['remainingPickups'] as List?) ?? [];
      } else {
        count = 0;
        rawList = [];
      }

      final pickups = rawList
          .whereType<Map<String, dynamic>>()
          .map(_mapPickup)
          .toList();

      final newLoading = {...state.loadingTripIds}..remove(tripId);

      state = state.copyWith(
        countByTripId: {...state.countByTripId, tripId: count},
        listByTripId: {...state.listByTripId, tripId: pickups},
        loadingTripIds: newLoading,
      );
    } catch (e, st) {
      debugPrint('[RemainingPickups] error for $tripId: $e\n$st');
      final newLoading = {...state.loadingTripIds}..remove(tripId);
      state = state.copyWith(
        loadingTripIds: newLoading,
        error: 'Failed to load pickups.',
      );
    }
  }

  /// Forces a fresh fetch regardless of cache.
  Future<void> refreshRemainingPickups(String tripId) async {
    // Remove from cache so fetchRemainingPickups proceeds
    state = state.copyWith(
      listByTripId: Map.from(state.listByTripId)..remove(tripId),
      countByTripId: Map.from(state.countByTripId)..remove(tripId),
    );
    await fetchRemainingPickups(tripId);
  }

  // ── Mapping ───────────────────────────────────────────────────────────────

  static RemainingPickup _mapPickup(Map<String, dynamic> json) {
    final client = json['client'] as Map<String, dynamic>? ?? {};
    return RemainingPickup(
      id: json['id'] as String? ?? '',
      firstName: client['firstName'] as String? ?? '',
      lastName: client['lastName'] as String? ?? '',
      phone: client['phone'] as String? ?? '',
      pickupOption: json['pickupOption'] as String? ?? '',
    );
  }
}
