import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../data/hub_inventory_provider.dart';
import '../../data/models/hub_batch_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Filter definition
// ─────────────────────────────────────────────────────────────────────────────

enum _Filter { all, stored, ready, released }

extension _FilterExt on _Filter {
  /// Label uses API total counts, not local list length.
  String label(HubInventoryState s) => switch (this) {
        _Filter.all => 'All (${s.totalAll})',
        _Filter.stored => 'Stored (${s.totalStored})',
        _Filter.ready => 'Ready (${s.totalReady})',
        _Filter.released => 'Released (${s.totalReleased})',
      };

  List<HubParcelItem> apply(HubInventoryState s) => switch (this) {
        _Filter.all => s.parcels,
        _Filter.stored => s.storedParcels,
        _Filter.ready => s.readyParcels,
        _Filter.released => s.releasedParcels,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class HubInventoryPage extends ConsumerStatefulWidget {
  const HubInventoryPage({super.key});

  @override
  ConsumerState<HubInventoryPage> createState() => _HubInventoryPageState();
}

class _HubInventoryPageState extends ConsumerState<HubInventoryPage> {
  _Filter _active = _Filter.all;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      ref.read(hubInventoryProvider.notifier).loadMore();
    }
  }

  void _setFilter(_Filter f) {
    if (f == _active) return;
    setState(() => _active = f);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsync = ref.watch(hubInventoryProvider);

    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 8.h, AppSpacing.pagePadding, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18.sp,
                      color: AppColors.slate800,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Hub Inventory',
                    style: AppTextStyles.headingMD.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16.h),

            // ── Filter chips — only shown when data is loaded ─────
            if (inventoryAsync.asData != null)
              SizedBox(
                height: 38.h,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding,
                  ),
                  children: _Filter.values.map((f) {
                    final s = inventoryAsync.asData!.value;
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: _FilterChip(
                        label: f.label(s),
                        isSelected: f == _active,
                        onTap: () => _setFilter(f),
                      ),
                    );
                  }).toList(),
                ),
              ),

            SizedBox(height: 16.h),

            // ── Content ───────────────────────────────────────────
            Expanded(
              child: inventoryAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.pagePadding),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 40.sp, color: AppColors.slate300),
                        SizedBox(height: 12.h),
                        Text(
                          'Could not load inventory.',
                          style: AppTextStyles.bodyMD
                              .copyWith(color: AppColors.slate500),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),
                        TextButton(
                          onPressed: () =>
                              ref.read(hubInventoryProvider.notifier).refresh(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (s) {
                  final items = _active.apply(s);

                  if (items.isEmpty && !s.isLoadingMore && !s.hasMore) {
                    return Center(
                      child: Text(
                        'No items found.',
                        style: AppTextStyles.bodyMD
                            .copyWith(color: AppColors.slate400),
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding,
                      0,
                      AppSpacing.pagePadding,
                      24.h,
                    ),
                    // +1 for the footer slot
                    itemCount: items.length + 1,
                    itemBuilder: (_, i) {
                      if (i < items.length) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: HubInventoryCard(item: items[i]),
                        );
                      }
                      // Footer slot — shows spinner, retry, or empty space
                      if (s.loadMoreError != null) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          child: Center(
                            child: TextButton(
                              onPressed: () => ref
                                  .read(hubInventoryProvider.notifier)
                                  .loadMore(),
                              child: const Text('Retry loading more'),
                            ),
                          ),
                        );
                      }
                      if (s.isLoadingMore) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: const Center(
                              child: CircularProgressIndicator()),
                        );
                      }
                      return SizedBox(height: 8.h);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter chip
// ─────────────────────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.slate100,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSM.copyWith(
            color: isSelected ? AppColors.white : AppColors.slate600,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inventory card — one card per parcel
// ─────────────────────────────────────────────────────────────────────────────

class HubInventoryCard extends StatelessWidget {
  const HubInventoryCard({super.key, required this.item});

  final HubParcelItem item;

  Color get _badgeBg => switch (item.bucket) {
        'STORED' => AppColors.primary100,
        'READY' => AppColors.secondary100,
        _ => AppColors.slate100,
      };

  Color get _badgeFg => switch (item.bucket) {
        'STORED' => AppColors.primary700,
        'READY' => AppColors.secondary600,
        _ => AppColors.slate600,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate200.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Parcel ref + status badge ───────────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  item.shortRef,
                  style: AppTextStyles.labelLG.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
              ),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _badgeBg,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  item.displayStatus,
                  style: AppTextStyles.labelSM.copyWith(
                    color: _badgeFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 4.h),

          // ── Booking reference ───────────────────────────────
          Text(
            'Booking ${item.bookingRef}',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
          ),

          SizedBox(height: 10.h),

          // ── Sender role → Recipient ─────────────────────────
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      item.senderLabel,
                      style: AppTextStyles.bodySM
                          .copyWith(color: AppColors.slate600),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Icon(Icons.north_east_rounded,
                          size: 12.sp, color: AppColors.slate400),
                    ),
                    Flexible(
                      child: Text(
                        item.recipientName,
                        style: AppTextStyles.bodySM
                            .copyWith(color: AppColors.slate600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(Icons.north_east_rounded,
                  size: 16.sp, color: AppColors.slate400),
            ],
          ),
        ],
      ),
    );
  }
}
