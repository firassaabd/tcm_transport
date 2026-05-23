import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/features/client/home/data/models/trip_model.dart';
import 'package:tcm_transport/features/client/home/data/trip_search_provider.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import 'widgets/trip_card.dart';

class ClientHomePage extends ConsumerStatefulWidget {
  const ClientHomePage({super.key});

  @override
  ConsumerState<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends ConsumerState<ClientHomePage> {
  int _filterIndex = 0;
  String _searchQuery = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  static const _minSearchLength = 2;

  void _onSearch(String query) {
    setState(() => _searchQuery = query);
    _debounce?.cancel();

    // Clear → restore cached all-trips immediately, no API call
    if (query.trim().isEmpty) {
      ref.read(tripSearchProvider.notifier).search('');
      return;
    }

    // Wait until the user has typed at least 2 characters AND
    // stopped typing for 600 ms before hitting the API.
    if (query.trim().length < _minSearchLength) return;

    _debounce = Timer(const Duration(milliseconds: 600), () {
      ref.read(tripSearchProvider.notifier).search(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tripSearchProvider);

    final isInitialLoad = state.isLoading && state.trips.isEmpty;
    final hasHardError =
        !state.isLoading && state.trips.isEmpty && state.errorMessage != null;

    Widget body;
    if (hasHardError) {
      body = _ErrorView(
        message: state.errorMessage!,
        onRetry: () => ref.read(tripSearchProvider.notifier).refresh(),
      );
    } else {
      body = _TripList(
        trips: state.trips,
        isLoading: isInitialLoad,
        isSearchLoading: state.isLoading && state.trips.isNotEmpty,
        filterIndex: _filterIndex,
        onFilterChanged: (i) {
          setState(() => _filterIndex = i);
          ref.read(tripSearchProvider.notifier).setFilter(i);
        },
        searchActive: _searchQuery.trim().isNotEmpty,
        isNearby: state.isNearby,
        isNearbyLoading: state.isLoading && state.isNearby,
        onNearbyTap: state.isLoading
            ? null
            : () => ref.read(tripSearchProvider.notifier).searchNearby(),
        errorMessage: state.errorMessage,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HomeHeader(onSearch: _onSearch),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onSearch});
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        16.h,
        AppSpacing.pagePadding,
        12.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Hello ',
                        style: AppTextStyles.displaySmall.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text: '\u{1F44B}',
                        style: TextStyle(
                          fontSize: 26,
                          fontFamily: 'Apple Color Emoji',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              _FilterButton(),
            ],
          ),
          SizedBox(height: 12.h),
          _CitySearchBar(onChanged: onSearch),
        ],
      ),
    );
  }
}

class _CitySearchBar extends StatefulWidget {
  const _CitySearchBar({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  State<_CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<_CitySearchBar> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0A0F172A),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 14.w),
          Icon(Icons.search_rounded, size: 20.sp, color: AppColors.slate400),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: _ctrl,
              textAlignVertical: TextAlignVertical.center,
              onChanged: (v) {
                setState(() => _hasText = v.isNotEmpty);
                widget.onChanged(v);
              },
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
              decoration: InputDecoration(
                hintText: context.l10n.searchCityHint,
                hintStyle: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate400,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
            ),
          ),
          if (_hasText)
            GestureDetector(
              onTap: () {
                _ctrl.clear();
                setState(() => _hasText = false);
                widget.onChanged('');
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Icon(
                  Icons.close_rounded,
                  size: 18.sp,
                  color: AppColors.slate400,
                ),
              ),
            )
          else
            SizedBox(width: 22.w),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 47.w,
        height: 47.w,
        decoration: BoxDecoration(
          color: const Color(0xFF2563EB).withOpacity(0.1),
          borderRadius: BorderRadius.circular(23.r),
        ),
        child: Icon(
          Icons.tune_rounded,
          size: 25.sp,
          color: const Color(0xFF2563EB),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip list
// ─────────────────────────────────────────────────────────────────────────────

class _TripList extends StatelessWidget {
  const _TripList({
    required this.trips,
    required this.isLoading,
    required this.isSearchLoading,
    required this.filterIndex,
    required this.onFilterChanged,
    required this.searchActive,
    required this.isNearby,
    required this.isNearbyLoading,
    required this.onNearbyTap,
    this.errorMessage,
  });

  final List<TripModel> trips;
  final bool isLoading; // true during initial all-trips fetch
  final bool isSearchLoading; // true during search refetch
  final int filterIndex;
  final ValueChanged<int> onFilterChanged;
  final bool searchActive;
  final bool isNearby; // true when current results are from GPS search
  final bool isNearbyLoading; // true while GPS + API call is in progress
  final VoidCallback? onNearbyTap; // null while any loading is in progress
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final filters = [
      context.l10n.allFilter,
      context.l10n.thisWeekFilter,
      context.l10n.thisMonthFilter,
    ];
    return CustomScrollView(
      slivers: [
        // Initial load — linear bar at the very top
        if (isLoading)
          const SliverToBoxAdapter(
            child: LinearProgressIndicator(minHeight: 3),
          ),

        // Filter chips row
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              16.h,
              AppSpacing.pagePadding,
              12.h,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // ── Nearby chip ────────────────────────
                  Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: GestureDetector(
                      onTap: onNearbyTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: isNearby ? AppColors.primary : AppColors.white,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: isNearby
                                ? AppColors.primary
                                : AppColors.slate200,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            isNearbyLoading
                                ? SizedBox(
                                    width: 13.sp,
                                    height: 13.sp,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: isNearby
                                          ? AppColors.white
                                          : AppColors.slate500,
                                    ),
                                  )
                                : Icon(
                                    Icons.near_me_rounded,
                                    size: 13.sp,
                                    color: isNearby
                                        ? AppColors.white
                                        : AppColors.slate500,
                                  ),
                            SizedBox(width: 5.w),
                            Text(
                              'Nearby',
                              style: AppTextStyles.labelLG.copyWith(
                                color: isNearby
                                    ? AppColors.white
                                    : AppColors.slate600,
                                fontWeight: isNearby
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Date filter chips ──────────────────
                  ...List.generate(filters.length, (i) {
                    final active = filterIndex == i;
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: GestureDetector(
                        onTap: () => onFilterChanged(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 7.h,
                          ),
                          decoration: BoxDecoration(
                            color: active ? AppColors.primary : AppColors.white,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.slate200,
                            ),
                          ),
                          child: Text(
                            filters[i],
                            style: AppTextStyles.labelLG.copyWith(
                              color: active
                                  ? AppColors.white
                                  : AppColors.slate600,
                              fontWeight: active
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),

        // Search refetch — thin bar below chips
        if (isSearchLoading)
          const SliverToBoxAdapter(
            child: LinearProgressIndicator(minHeight: 2),
          ),

        // Inline error banner
        if (errorMessage != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                8.h,
                AppSpacing.pagePadding,
                0,
              ),
              child: Text(
                errorMessage!,
                style: AppTextStyles.bodySM.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            ),
          ),

        // Result count
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              0,
              AppSpacing.pagePadding,
              10.h,
            ),
            child: Text(
              '${trips.length} trip${trips.length != 1 ? 's' : ''} available',
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
            ),
          ),
        ),

        // Cards or empty state
        trips.isEmpty
            ? SliverFillRemaining(
                child: _EmptyState(searchActive: searchActive),
              )
            : SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  0,
                  AppSpacing.pagePadding,
                  24.h,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => Padding(
                      padding: EdgeInsets.only(bottom: 14.h),
                      child: TripCard(
                        trip: trips[i],
                        onBook: () => context.push(
                          '/client/trips/${trips[i].id}',
                          extra: trips[i],
                        ),
                      ),
                    ),
                    childCount: trips.length,
                  ),
                ),
              ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty / Error states
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.searchActive});
  final bool searchActive;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flight_land_outlined,
            size: 52.sp,
            color: AppColors.slate300,
          ),
          SizedBox(height: 14.h),
          Text(
            'No trips found',
            style: AppTextStyles.headingSM.copyWith(color: AppColors.slate700),
          ),
          SizedBox(height: 6.h),
          Text(
            searchActive
                ? 'Try a different city name'
                : 'Try a different filter',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 52.sp,
              color: AppColors.slate300,
            ),
            SizedBox(height: 14.h),
            Text(
              'Could not load trips',
              style: AppTextStyles.headingSM.copyWith(
                color: AppColors.slate700,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.retryAction),
            ),
          ],
        ),
      ),
    );
  }
}
