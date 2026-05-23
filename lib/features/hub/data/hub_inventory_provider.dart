import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import 'hub_repository.dart';
import 'hub_session_provider.dart';
import 'models/hub_batch_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// State
// ─────────────────────────────────────────────────────────────────────────────

class HubInventoryState {
  const HubInventoryState({
    required this.parcels,
    required this.totalAll,
    required this.totalStored,
    required this.totalReady,
    required this.totalReleased,
    required this.currentPage,
    required this.maxTotalPages,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  /// All parcels loaded so far.
  final List<HubParcelItem> parcels;

  /// API-reported total counts — fixed from the first response.
  final int totalAll;
  final int totalStored;
  final int totalReady;
  final int totalReleased;

  final int currentPage;
  final int maxTotalPages;

  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => currentPage < maxTotalPages;

  List<HubParcelItem> get storedParcels =>
      parcels.where((p) => p.bucket == 'STORED').toList();

  List<HubParcelItem> get readyParcels =>
      parcels.where((p) => p.bucket == 'READY').toList();

  List<HubParcelItem> get releasedParcels =>
      parcels.where((p) => p.bucket == 'RELEASED').toList();

  HubInventoryState copyWith({
    List<HubParcelItem>? parcels,
    int? currentPage,
    int? maxTotalPages,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearError = false,
  }) =>
      HubInventoryState(
        parcels: parcels ?? this.parcels,
        totalAll: totalAll,
        totalStored: totalStored,
        totalReady: totalReady,
        totalReleased: totalReleased,
        currentPage: currentPage ?? this.currentPage,
        maxTotalPages: maxTotalPages ?? this.maxTotalPages,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError:
            clearError ? null : (loadMoreError ?? this.loadMoreError),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Notifier
// ─────────────────────────────────────────────────────────────────────────────

class HubInventoryNotifier extends AsyncNotifier<HubInventoryState> {
  @override
  Future<HubInventoryState> build() async {
    final session = await ref.watch(hubSessionProvider.future);
    final hubId = session.first?.id;
    if (hubId == null || hubId.isEmpty) {
      throw Exception('No hub associated with this account.');
    }

    final result =
        await ref.read(hubRepositoryProvider).getBatches(hubId, page: 1);

    return result.when(
      onSuccess: (data) => HubInventoryState(
        parcels: data.allParcels,
        totalAll: data.countParcels,
        totalStored: data.stored.countParcels,
        totalReady: data.ready.countParcels,
        totalReleased: data.released.countParcels,
        currentPage: 1,
        maxTotalPages: 0, // API has no pagination meta — all data in one response
      ),
      onFailure: (e) => throw Exception(e.message),
    );
  }

  /// Fetches the next page and appends its parcels.
  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));

    final session = await ref.read(hubSessionProvider.future);
    final hubId = session.first?.id;
    if (hubId == null || hubId.isEmpty) return;

    final nextPage = current.currentPage + 1;
    final result = await ref
        .read(hubRepositoryProvider)
        .getBatches(hubId, page: nextPage);

    final latest = state.asData?.value;
    if (latest == null) return;

    result.when(
      onSuccess: (data) {
        state = AsyncData(
          latest.copyWith(
            parcels: [...latest.parcels, ...data.allParcels],
            currentPage: nextPage,
            maxTotalPages: 0,
            isLoadingMore: false,
          ),
        );
      },
      onFailure: (e) {
        state = AsyncData(
          latest.copyWith(isLoadingMore: false, loadMoreError: e.message),
        );
      },
    );
  }

  Future<void> refresh() async => ref.invalidateSelf();
}

final hubInventoryProvider =
    AsyncNotifierProvider<HubInventoryNotifier, HubInventoryState>(
  HubInventoryNotifier.new,
);
