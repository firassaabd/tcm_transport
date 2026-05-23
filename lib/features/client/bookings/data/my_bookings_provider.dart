import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/constants/api_endpoints.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/core/network/error_interceptor.dart';
import 'package:tcm_transport/features/client/bookings/data/models/my_booking_model.dart';

const _pageLimit = 10;

// ── API ───────────────────────────────────────────────────────────────────────

class MyBookingsApi {
  const MyBookingsApi(this._dio);
  final Dio _dio;

  Future<MyBookingItem> fetchById(String bookingId) async {
    final response = await _dio.get<dynamic>('/bookings/$bookingId');
    final data = response.data;
    final Map<String, dynamic> json;
    if (data is Map<String, dynamic>) {
      json = data;
    } else if (data is Map && data['data'] is Map<String, dynamic>) {
      json = data['data'] as Map<String, dynamic>;
    } else {
      throw Exception('Unexpected response format');
    }
    return MyBookingItem.fromJson(json);
  }

  Future<List<MyBookingItem>> fetch({
    required String groupCategory,
    required int page,
  }) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.myBookings,
      queryParameters: {
        'page': page,
        'limit': _pageLimit,
        'groupCategory': groupCategory,
      },
    );

    final data = response.data;
    final List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is Map && data['data'] is List) {
      list = data['data'] as List;
    } else {
      list = [];
    }

    return list
        .cast<Map<String, dynamic>>()
        .map(MyBookingItem.fromJson)
        .toList();
  }
}

final _myBookingsApiProvider = Provider<MyBookingsApi>(
  (ref) => MyBookingsApi(ref.watch(dioClientProvider)),
);

// ── State ─────────────────────────────────────────────────────────────────────

class MyBookingsState {
  const MyBookingsState({
    this.cachedBookings = const {},
    this.currentPage = const {},
    this.hasMore = const {},
    this.isLoading = const {},
    this.isPaginating = const {},
    this.errorMessages = const {},
  });

  /// category → fetched items (presence of key means "already loaded")
  final Map<String, List<MyBookingItem>> cachedBookings;

  /// category → last successfully fetched page number
  final Map<String, int> currentPage;

  /// category → whether more pages remain
  final Map<String, bool> hasMore;

  /// category → true while the FIRST page is loading
  final Map<String, bool> isLoading;

  /// category → true while a SUBSEQUENT page is loading
  final Map<String, bool> isPaginating;

  /// category → error message (null = no error)
  final Map<String, String?> errorMessages;

  bool isCategoryLoaded(String category) =>
      cachedBookings.containsKey(category);

  List<MyBookingItem> bookingsFor(String category) =>
      cachedBookings[category] ?? const [];

  MyBookingsState copyWith({
    Map<String, List<MyBookingItem>>? cachedBookings,
    Map<String, int>? currentPage,
    Map<String, bool>? hasMore,
    Map<String, bool>? isLoading,
    Map<String, bool>? isPaginating,
    Map<String, String?>? errorMessages,
  }) => MyBookingsState(
    cachedBookings: cachedBookings ?? this.cachedBookings,
    currentPage: currentPage ?? this.currentPage,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isPaginating: isPaginating ?? this.isPaginating,
    errorMessages: errorMessages ?? this.errorMessages,
  );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class MyBookingsNotifier extends Notifier<MyBookingsState> {
  @override
  MyBookingsState build() => const MyBookingsState();

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Fetches page 1 for [category]. No-op if already cached.
  Future<void> fetchCategory(String category) async {
    if (state.isCategoryLoaded(category)) return;
    await _fetchPage(category: category, page: 1, isFirst: true);
  }

  /// Appends the next page for [category].
  ///
  /// Guards: skipped when already paginating, no more pages, or not yet
  /// loaded (call [fetchCategory] first).
  Future<void> loadMore(String category) async {
    if (state.isPaginating[category] == true) return;
    if (state.hasMore[category] == false) return;
    if (!state.isCategoryLoaded(category)) return;

    final nextPage = (state.currentPage[category] ?? 1) + 1;
    await _fetchPage(category: category, page: nextPage, isFirst: false);
  }

  /// Clears the cache for [category] so the next [fetchCategory] call
  /// re-fetches from page 1 (useful after a new booking is created).
  void invalidate(String category) {
    state = state.copyWith(
      cachedBookings: Map.from(state.cachedBookings)..remove(category),
      currentPage: Map.from(state.currentPage)..remove(category),
      hasMore: Map.from(state.hasMore)..remove(category),
      errorMessages: Map.from(state.errorMessages)..remove(category),
    );
  }

  // ── Internal ───────────────────────────────────────────────────────────────

  Future<void> _fetchPage({
    required String category,
    required int page,
    required bool isFirst,
  }) async {
    // Mark loading
    if (isFirst) {
      state = state.copyWith(
        isLoading: {...state.isLoading, category: true},
        errorMessages: {...state.errorMessages, category: null},
      );
    } else {
      state = state.copyWith(
        isPaginating: {...state.isPaginating, category: true},
      );
    }

    try {
      final items = await ref
          .read(_myBookingsApiProvider)
          .fetch(groupCategory: category, page: page);

      final existing = isFirst ? <MyBookingItem>[] : state.bookingsFor(category);
      final merged = [...existing, ...items];

      state = state.copyWith(
        cachedBookings: {...state.cachedBookings, category: merged},
        currentPage: {...state.currentPage, category: page},
        hasMore: {...state.hasMore, category: items.length >= _pageLimit},
        isLoading: {...state.isLoading, category: false},
        isPaginating: {...state.isPaginating, category: false},
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response!.data['message'] as String?
              : null) ??
          e.message ??
          'Failed to load bookings.';
      _handleError(category: category, isFirst: isFirst, msg: msg);
    } catch (e) {
      final msg = e is ApiException ? e.message : e.toString();
      _handleError(category: category, isFirst: isFirst, msg: msg);
    }
  }

  void _handleError({
    required String category,
    required bool isFirst,
    required String msg,
  }) {
    if (isFirst) {
      state = state.copyWith(
        isLoading: {...state.isLoading, category: false},
        errorMessages: {...state.errorMessages, category: msg},
      );
    } else {
      // Silent fail for pagination — keep what we have, just stop the spinner
      state = state.copyWith(
        isPaginating: {...state.isPaginating, category: false},
      );
    }
  }
}

final myBookingsProvider =
    NotifierProvider<MyBookingsNotifier, MyBookingsState>(
      MyBookingsNotifier.new,
    );

// ── Single booking by ID ──────────────────────────────────────────────────────
//
// FutureProvider.family: auto-cached per bookingId while alive.
// Re-fetch via ref.invalidate(singleBookingProvider(bookingId)).

final singleBookingProvider =
    FutureProvider.family<MyBookingItem, String>((ref, bookingId) async {
  final api = ref.read(_myBookingsApiProvider);
  return api.fetchById(bookingId);
});
