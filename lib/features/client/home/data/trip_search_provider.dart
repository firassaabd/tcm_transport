import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/error_interceptor.dart';
import 'models/trip_model.dart';

// ── Raw API ───────────────────────────────────────────────────────────────────

class TripSearchApi {
  const TripSearchApi(this._dio);
  final Dio _dio;

  /// Search trips with optional city/country query and optional date range.
  ///
  /// Both [from] and [to] are set to the same search value — the backend
  /// matches against departureCity, departureCountry, arrivalCity, and
  /// arrivalCountry, so a single value covers both directions.
  Future<List<TripModel>> search({
    String? from,
    String? to,
    DateTime? dateFrom,
    DateTime? dateTo,
    double? lat,
    double? lng,
  }) async {
    final params = <String, dynamic>{};

    // Nearby mode: lat + lng only — do NOT send from/to
    if (lat != null && lng != null) {
      params['lat'] = lat;
      params['lng'] = lng;
    } else {
      if (from != null && from.trim().isNotEmpty) params['from'] = from.trim();
      if (to != null && to.trim().isNotEmpty) params['to'] = to.trim();
      if (dateFrom != null) params['dateFrom'] = _toIso(dateFrom);
      if (dateTo != null) params['dateTo'] = _toIso(dateTo);
    }

    final response = await _dio.get<dynamic>(
      ApiEndpoints.searchTrips,
      queryParameters: params.isEmpty ? null : params,
    );

    final data = response.data;
    List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is Map && data['data'] is List) {
      list = data['data'] as List;
    } else if (data is Map && data['trips'] is List) {
      list = data['trips'] as List;
    } else {
      list = [];
    }

    return list.cast<Map<String, dynamic>>().map(TripModel.fromJson).toList();
  }

  /// Formats a DateTime as ISO 8601 UTC string matching the backend format:
  /// e.g. "2026-03-27T06:00:00.000Z"
  static String _toIso(DateTime dt) => dt.toUtc().toIso8601String();
}

final _tripSearchApiProvider = Provider<TripSearchApi>(
  (ref) => TripSearchApi(ref.watch(dioClientProvider)),
);

// ── State ─────────────────────────────────────────────────────────────────────

class TripSearchState {
  const TripSearchState({
    this.trips = const [],
    this.isLoading = false,
    this.errorMessage,
    this.query = '',
    this.filterIndex = 0,
    this.isNearby = false,
  });

  final List<TripModel> trips;
  final bool isLoading;
  final String? errorMessage;
  final String query;

  /// 0 = All  /  1 = This Week (+7 days)  /  2 = This Month (+30 days)
  final int filterIndex;

  /// True when the current results were fetched via GPS nearby search.
  final bool isNearby;

  TripSearchState copyWith({
    List<TripModel>? trips,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? query,
    int? filterIndex,
    bool? isNearby,
  }) => TripSearchState(
    trips: trips ?? this.trips,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    query: query ?? this.query,
    filterIndex: filterIndex ?? this.filterIndex,
    isNearby: isNearby ?? this.isNearby,
  );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class TripSearchNotifier extends Notifier<TripSearchState> {
  /// Cached result of the no-filter, no-query fetch — restored instantly when
  /// the user clears the search bar while "All" is selected.
  List<TripModel> _allTrips = [];

  @override
  TripSearchState build() {
    Future.microtask(_fetchAll);
    return const TripSearchState(isLoading: true);
  }

  // ── Initial load ──────────────────────────────────────────────────────────

  Future<void> _fetchAll() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      _allTrips = await ref.read(_tripSearchApiProvider).search();
      state = TripSearchState(trips: _allTrips);
    } on DioException catch (e) {
      final msg =
          (e.response?.data is Map
              ? e.response!.data['message'] as String?
              : null) ??
          e.message ??
          'Failed to load trips.';
      state = TripSearchState(errorMessage: msg);
    } catch (e) {
      state = TripSearchState(
        errorMessage: e is ApiException ? e.message : e.toString(),
      );
    }
  }

  Future<void> refresh() =>
      _runFetch(query: state.query, filterIndex: state.filterIndex);

  // ── Search (debounced in the UI layer) ────────────────────────────────────

  Future<void> search(String query) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      // No query + no date filter → restore cache instantly, no network call
      if (state.filterIndex == 0) {
        state = TripSearchState(trips: _allTrips, query: '', filterIndex: 0);
        return;
      }
      // Date filter still active → re-fetch with dates only
      await _runFetch(query: '', filterIndex: state.filterIndex);
      return;
    }

    // Capitalize first letter only, preserve the rest
    final q = trimmed[0].toUpperCase() + trimmed.substring(1);
    await _runFetch(query: q, filterIndex: state.filterIndex);
  }

  // ── Filter chip (called when user taps All / This Week / This Month) ──────

  Future<void> setFilter(int index) async {
    // "All" + no active query → restore cache instantly, no network call
    if (index == 0 && state.query.isEmpty) {
      state = TripSearchState(trips: _allTrips, query: '', filterIndex: 0);
      return;
    }
    await _runFetch(query: state.query, filterIndex: index);
  }

  // ── Nearby search ────────────────────────────────────────────────────────

  /// Requests GPS permission, gets the current position, and fetches trips
  /// near that location. Only lat/lng are sent — text query and date filters
  /// are intentionally ignored for this mode.
  Future<void> searchNearby() async {
    state = state.copyWith(isLoading: true, clearError: true, isNearby: true);

    try {
      // 1) Check / request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLoading: false,
          isNearby: false,
          errorMessage: permission == LocationPermission.deniedForever
              ? 'Location permission is permanently denied. Please enable it in Settings.'
              : 'Location permission denied.',
        );
        return;
      }

      // 2) Check GPS service
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(
          isLoading: false,
          isNearby: false,
          errorMessage: 'GPS is disabled. Please turn on location services.',
        );
        return;
      }

      // 3) Get position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // 4) Fetch trips with lat/lng + active date filter (if any)
      final (dateFrom, dateTo) = _dateRange(state.filterIndex);
      final trips = await ref
          .read(_tripSearchApiProvider)
          .search(
            lat: position.latitude,
            lng: position.longitude,
            dateFrom: dateFrom,
            dateTo: dateTo,
          );

      state = TripSearchState(
        trips: trips,
        query: '',
        filterIndex: state.filterIndex,
        isNearby: true,
      );
    } on DioException catch (e) {
      final msg =
          (e.response?.data is Map
              ? e.response!.data['message'] as String?
              : null) ??
          e.message ??
          'Failed to load nearby trips.';
      state = state.copyWith(
        isLoading: false,
        isNearby: false,
        errorMessage: msg,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isNearby: false,
        errorMessage: e is ApiException ? e.message : e.toString(),
      );
    }
  }

  // ── Combined fetch ────────────────────────────────────────────────────────

  Future<void> _runFetch({
    required String query,
    required int filterIndex,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      query: query,
      filterIndex: filterIndex,
    );

    try {
      final api = ref.read(_tripSearchApiProvider);
      final q = query.isNotEmpty ? query : null;
      final (dateFrom, dateTo) = _dateRange(filterIndex);

      final trips = await api.search(
        from: q,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );

      // Keep the all-trips cache fresh whenever we fetch without constraints
      if (filterIndex == 0 && query.isEmpty) _allTrips = trips;

      state = TripSearchState(
        trips: trips,
        query: query,
        filterIndex: filterIndex,
      );
    } on DioException catch (e) {
      final msg =
          (e.response?.data is Map
              ? e.response!.data['message'] as String?
              : null) ??
          e.message ??
          'Search failed.';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e is ApiException ? e.message : e.toString(),
      );
    }
  }

  // ── Date range helpers ────────────────────────────────────────────────────

  /// Returns (dateFrom, dateTo) for the given filter index.
  ///   0 → no dates
  ///   1 → now … now + 7 days            (This Week)
  ///   2 → now … last day of this month  (This Month)
  (DateTime?, DateTime?) _dateRange(int filterIndex) {
    final now = DateTime.now().toUtc();
    return switch (filterIndex) {
      1 => (now, now.add(const Duration(days: 7))),
      // DateTime(year, month+1, 0) gives the last day of the current month
      2 => (now, DateTime.utc(now.year, now.month + 1, 0)),
      _ => (null, null),
    };
  }
}

final tripSearchProvider =
    NotifierProvider<TripSearchNotifier, TripSearchState>(
      TripSearchNotifier.new,
    );
