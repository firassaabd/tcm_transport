import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/partner/trips/data/models/partner_trip_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// State
// ─────────────────────────────────────────────────────────────────────────────

class TripsState {
  const TripsState({
    this.trips = const [],
    this.isLoading = false,
    this.error,
    this.activatedTrips = const [],
    this.activatedTripsLoading = false,
    this.activatedTripsError,
  });

  final List<PartnerTrip> trips;
  final bool isLoading;
  final String? error;

  final List<PartnerTrip> activatedTrips;
  final bool activatedTripsLoading;
  final String? activatedTripsError;

  TripsState copyWith({
    List<PartnerTrip>? trips,
    bool? isLoading,
    String? error,
    List<PartnerTrip>? activatedTrips,
    bool? activatedTripsLoading,
    String? activatedTripsError,
  }) => TripsState(
    trips: trips ?? this.trips,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    activatedTrips: activatedTrips ?? this.activatedTrips,
    activatedTripsLoading:
        activatedTripsLoading ?? this.activatedTripsLoading,
    activatedTripsError: activatedTripsError,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────────────────────────

final tripsControllerProvider = NotifierProvider<TripsController, TripsState>(
  TripsController.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Controller
// ─────────────────────────────────────────────────────────────────────────────

class TripsController extends Notifier<TripsState> {
  @override
  TripsState build() {
    Future.microtask(fetchTrips);
    Future.microtask(getActivatedTrips);
    return const TripsState(isLoading: true, activatedTripsLoading: true);
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<void> fetchTrips() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.get('/transporteur/trips/me');

      final raw = response.data;
      final List<dynamic> list;
      if (raw is List) {
        list = raw;
      } else if (raw is Map && raw['data'] is List) {
        list = raw['data'] as List;
      } else {
        list = [];
      }

      final trips = <PartnerTrip>[];
      for (final item in list) {
        if (item is! Map<String, dynamic>) continue;
        try {
          trips.add(_mapTrip(item));
        } catch (e, st) {
          debugPrint('[TripsController] skipped trip – parse error: $e\n$st');
        }
      }
      debugPrint('[TripsController] mapped ${trips.length} trip(s)');

      state = state.copyWith(trips: trips, isLoading: false);
    } catch (e, st) {
      debugPrint('[TripsController] fetch error: $e\n$st');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load trips. Please try again.',
      );
    }
  }

  Future<void> getActivatedTrips() async {
    state = state.copyWith(
      activatedTripsLoading: true,
      activatedTripsError: null,
    );
    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.get('/transporteur/trips/activated-trips');

      final raw = response.data;
      final List<dynamic> list;
      if (raw is List) {
        list = raw;
      } else if (raw is Map && raw['data'] is List) {
        list = raw['data'] as List;
      } else {
        list = [];
      }

      final trips = <PartnerTrip>[];
      for (final item in list) {
        if (item is! Map<String, dynamic>) continue;
        try {
          trips.add(_mapActivatedTrip(item));
        } catch (e, st) {
          debugPrint('[TripsController] skipped activated trip: $e\n$st');
        }
      }

      state = state.copyWith(
        activatedTrips: trips,
        activatedTripsLoading: false,
      );
    } catch (e, st) {
      debugPrint('[TripsController] activated trips error: $e\n$st');
      state = state.copyWith(
        activatedTripsLoading: false,
        activatedTripsError: 'Failed to load active trips.',
      );
    }
  }

  // ── Mutations ──────────────────────────────────────────────────────────────

  Future<({bool success, String? error, String? tripId})> createTrip({
    required String departureCountry,
    required String departureCity,
    required String arrivalCountry,
    required String arrivalCity,
    required DateTime departureDate,
    required DateTime arrivalDate,
    required double capacityKg,
    required double capacityM3,
    required List<Map<String, dynamic>> pricingRules,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.post(
        '/transporteur/trips',
        data: {
          'departureCountry': departureCountry,
          'departureCity': departureCity,
          'arrivalCountry': arrivalCountry,
          'arrivalCity': arrivalCity,
          'departureDate': departureDate.toUtc().toIso8601String(),
          'arrivalDate': arrivalDate.toUtc().toIso8601String(),
          'capacityKg': capacityKg,
          'capacityM3': capacityM3,
          'currency': 'EUR',
          'pricingRules': pricingRules,
          'templateStopIds': <String>[],
        },
      );
      final tripId =
          (response.data is Map ? response.data['id'] as String? : null) ?? '';
      state = state.copyWith(isLoading: false);
      await fetchTrips();
      return (success: true, error: null, tripId: tripId);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'An error occurred'
          : 'An error occurred';
      state = state.copyWith(isLoading: false, error: msg);
      return (success: false, error: msg, tripId: null);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return (success: false, error: 'An error occurred', tripId: null);
    }
  }

  Future<({bool success, String? error})> updateTrip({
    required String tripId,
    required DateTime departureDate,
    required DateTime arrivalDate,
    required double capacityKg,
    required double capacityM3,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioClientProvider);
      await dio.patch(
        '/transporteur/trips/$tripId',
        data: {
          'departureDate': departureDate.toUtc().toIso8601String(),
          'arrivalDate': arrivalDate.toUtc().toIso8601String(),
          'capacityKg': capacityKg,
          'capacityM3': capacityM3,
          'currency': 'EUR',
        },
      );
      state = state.copyWith(isLoading: false);
      await fetchTrips();
      return (success: true, error: null);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'An error occurred'
          : 'An error occurred';
      state = state.copyWith(isLoading: false, error: msg);
      return (success: false, error: msg);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return (success: false, error: 'An error occurred');
    }
  }

  Future<({bool success, String? error})> deleteTrip(String tripId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioClientProvider);
      await dio.delete('/transporteur/trips/$tripId/delete');
      state = state.copyWith(isLoading: false);
      await fetchTrips();
      return (success: true, error: null);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'Failed to delete trip'
          : 'Failed to delete trip';
      state = state.copyWith(isLoading: false, error: msg);
      return (success: false, error: msg);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return (success: false, error: 'Failed to delete trip');
    }
  }

  Future<({bool success, String? error})> publishTrip(String tripId) async {
    try {
      final dio = ref.read(dioClientProvider);
      await dio.post('/transporteur/trips/$tripId/publish');
      await fetchTrips();
      return (success: true, error: null);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'Failed to activate trip'
          : 'Failed to activate trip';
      return (success: false, error: msg);
    } catch (e) {
      return (success: false, error: 'Failed to activate trip');
    }
  }

  Future<({bool success, String? error})> holdTrip(String tripId) async {
    try {
      final dio = ref.read(dioClientProvider);
      await dio.post('/transporteur/trips/$tripId/hold');
      await fetchTrips();
      return (success: true, error: null);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ??
                'Failed to deactivate trip'
          : 'Failed to deactivate trip';
      return (success: false, error: msg);
    } catch (e) {
      return (success: false, error: 'Failed to deactivate trip');
    }
  }

  Future<({bool success, String? error})> resumeTrip(String tripId) async {
    try {
      final dio = ref.read(dioClientProvider);
      await dio.post('/transporteur/trips/$tripId/resume');
      await fetchTrips();
      return (success: true, error: null);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'Failed to resume trip'
          : 'Failed to resume trip';
      return (success: false, error: msg);
    } catch (e) {
      return (success: false, error: 'Failed to resume trip');
    }
  }

  Future<({bool success, String? error})> duplicateTrip(String tripId) async {
    try {
      final dio = ref.read(dioClientProvider);
      await dio.post('/transporteur/trips/$tripId/duplicate');
      await fetchTrips();
      return (success: true, error: null);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'Failed to duplicate trip'
          : 'Failed to duplicate trip';
      return (success: false, error: msg);
    } catch (e) {
      return (success: false, error: 'Failed to duplicate trip');
    }
  }

  // ── Mapping helpers ────────────────────────────────────────────────────────

  static PartnerTrip _mapActivatedTrip(Map<String, dynamic> json) {
    return PartnerTrip(
      id: json['id'] as String? ?? '',
      origin: json['departureCity'] as String? ?? '',
      destination: json['arrivalCity'] as String? ?? '',
      departureDate:
          DateTime.tryParse(json['departureDate'] as String? ?? '') ??
          DateTime.now(),
      arrivalDate: json['arrivalDate'] != null
          ? DateTime.tryParse(json['arrivalDate'].toString())
          : null,
      departureCountry: json['departureCountry'] as String? ?? '',
      arrivalCountry: json['arrivalCountry'] as String? ?? '',
      totalCapacityKg: _toDouble(json['capacityKg']),
      usedCapacityKg: _toDouble(json['usedKg']),
      totalCapacityM3: _toDouble(json['capacityM3']),
      shipmentCount: (json['bookingsCount'] as num?)?.toInt() ?? 0,
      stops: const [],
      fullStops: const [],
      status: TripStatus.active,
      priceRanges: const [],
    );
  }

  static PartnerTrip _mapTrip(Map<String, dynamic> json) {
    final capacityKg = _toDouble(json['capacityKg']);
    final usedPct = _toDouble(json['capacityUsedKgPercent']);
    final usedCapacityKg = capacityKg * (usedPct / 100);

    final rawStops = (json['stops'] as List?) ?? [];
    final fullStops = <TripStop>[];
    final stopCities = <String>[];

    for (var i = 0; i < rawStops.length; i++) {
      final s = rawStops[i];
      if (s is! Map<String, dynamic>) continue;
      final city = s['city'] as String? ?? '';
      if (city.isNotEmpty) stopCities.add(city);

      // Parse openDate — API returns full ISO, extract date part only
      final rawOpenDate = s['openDate'] as String?;
      String? openDate;
      if (rawOpenDate != null && rawOpenDate.isNotEmpty) {
        openDate = rawOpenDate.length >= 10
            ? rawOpenDate.substring(0, 10)
            : rawOpenDate;
      }

      fullStops.add(
        TripStop(
          id:
              s['id'] as String? ??
              'ts_${DateTime.now().millisecondsSinceEpoch}_$i',
          name: city,
          address: s['address'] as String? ?? '',
          country: s['country'] as String?,
          allowPickup: s['allowPickup'] as bool? ?? true,
          allowDropoff: s['allowDropoff'] as bool? ?? true,
          order: (s['order'] as num?)?.toInt() ?? i,
          openDate: openDate,
          openTime: s['openTime'] as String?,
          closeTime: s['closeTime'] as String?,
        ),
      );
    }

    return PartnerTrip(
      id: json['id'] as String? ?? '',
      origin: json['departureCity'] as String? ?? '',
      destination: json['arrivalCity'] as String? ?? '',
      departureDate:
          DateTime.tryParse(json['departureDate'] as String? ?? '') ??
          DateTime.now(),
      arrivalDate: json['arrivalDate'] != null
          ? DateTime.tryParse(json['arrivalDate']?.toString() ?? '')
          : null,
      departureCountry: json['departureCountry'] as String? ?? '',
      arrivalCountry: json['arrivalCountry'] as String? ?? '',
      totalCapacityKg: capacityKg,
      usedCapacityKg: usedCapacityKg,
      totalCapacityM3: _toDouble(json['capacityM3']),
      shipmentCount: (json['bookingsCount'] as num?)?.toInt() ?? 0,
      stops: stopCities,
      fullStops: fullStops,
      status: _statusFromApi(json['status'] as String? ?? ''),
      priceRanges: _mapPricingRules(json['pricingRules']),
    );
  }

  static List<PriceRange> _mapPricingRules(dynamic raw) {
    if (raw is! List) return [];
    final result = <PriceRange>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      try {
        result.add(
          PriceRange(
            id: item['id'] as String? ?? UniqueKey().toString(),
            minKg: _toDouble(item['minKg']),
            maxKg: _toDouble(item['maxKg']),
            pricePerKg: _toDouble(item['price']),
          ),
        );
      } catch (e) {
        debugPrint('[TripsController] skipped pricing rule: $e');
      }
    }
    return result;
  }

  static TripStatus _statusFromApi(String s) => switch (s.toUpperCase()) {
    'PUBLISHED' => TripStatus.active,
    'DRAFT' => TripStatus.draft,
    'ON_HOLD' => TripStatus.inactive,
    _ => TripStatus.draft,
  };

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}
