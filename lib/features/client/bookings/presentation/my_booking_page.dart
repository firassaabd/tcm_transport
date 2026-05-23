import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_list_model.dart';
import 'package:tcm_transport/features/client/bookings/data/models/my_booking_model.dart';
import 'package:tcm_transport/features/client/bookings/data/my_bookings_provider.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ── Category keys aligned with the API ────────────────────────────────────────
const _categoryKeys = ['ACTIVE', 'COMPLETED', 'CANCELLED'];
const _tabEnums = [BookingTab.active, BookingTab.completed, BookingTab.cancelled];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categoryKeys.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header + tab bar ────────────────────────
            Container(
              color: const Color(0xFFF8FAFC),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                20.h,
                AppSpacing.pagePadding,
                16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.myBookings,
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  _SegmentedTabs(controller: _tabCtrl),
                ],
              ),
            ),

            // ── Sliding tab view ─────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                physics: const BouncingScrollPhysics(),
                children: List.generate(_categoryKeys.length, (i) {
                  return _BookingTabContent(
                    key: ValueKey(_categoryKeys[i]),
                    category: _categoryKeys[i],
                    tab: _tabEnums[i],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Per-category tab content — owns scroll controller + keep-alive
// ─────────────────────────────────────────────────────────────────────────────

class _BookingTabContent extends ConsumerStatefulWidget {
  const _BookingTabContent({
    super.key,
    required this.category,
    required this.tab,
  });

  final String category;
  final BookingTab tab;

  @override
  ConsumerState<_BookingTabContent> createState() => _BookingTabContentState();
}

class _BookingTabContentState extends ConsumerState<_BookingTabContent>
    with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollCtrl;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollCtrl = ScrollController()..addListener(_onScroll);

    // Trigger initial fetch after the first frame (no-op if already cached)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(myBookingsProvider.notifier).fetchCategory(widget.category);
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final pos = _scrollCtrl.offset;
    // Trigger 200 px before the bottom to feel seamless
    if (pos >= max - 200) {
      ref.read(myBookingsProvider.notifier).loadMore(widget.category);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin

    final st = ref.watch(myBookingsProvider);
    final items = st.bookingsFor(widget.category);
    final isFirstLoad = st.isLoading[widget.category] == true && items.isEmpty;
    final isPaginating = st.isPaginating[widget.category] == true;
    final error = st.errorMessages[widget.category];

    // ── Full-page loading spinner (first load only) ──
    if (isFirstLoad) {
      return const Center(child: CircularProgressIndicator());
    }

    // ── First-load error ─────────────────────────────
    if (items.isEmpty && error != null) {
      return _ErrorState(
        message: error,
        onRetry: () {
          ref.read(myBookingsProvider.notifier).invalidate(widget.category);
          ref.read(myBookingsProvider.notifier).fetchCategory(widget.category);
        },
      );
    }

    // ── Empty state ──────────────────────────────────
    if (items.isEmpty) {
      return _EmptyState(tab: widget.tab);
    }

    // ── Populated list with optional bottom paginator ─
    return ListView.builder(
      controller: _scrollCtrl,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        10.h,
        AppSpacing.pagePadding,
        24.h,
      ),
      // Extra item slot for the pagination loader
      itemCount: items.length + (isPaginating ? 1 : 0),
      itemBuilder: (context, i) {
        // Bottom loader
        if (i == items.length) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final item = items[i];
        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: _BookingCard(
            booking: item,
            onTap: () => context.push(
              '${AppRoutes.bookingDetail}/${item.id}',
              extra: item.toBookingDetail(),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Segmented tab bar — custom pill style with smooth sliding indicator
// ─────────────────────────────────────────────────────────────────────────────

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({required this.controller});
  final TabController controller;

  static const _labels = ['Active', 'Completed', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color.fromARGB(156, 222, 225, 228),
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowSm,
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: EdgeInsets.zero,
        dividerColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.slate500,
        labelStyle: AppTextStyles.labelMD.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 13.sp,
        ),
        unselectedLabelStyle: AppTextStyles.labelMD.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 13.sp,
        ),
        padding: EdgeInsets.zero,
        labelPadding: EdgeInsets.only(top: 3),
        tabs: _labels
            .map(
              (l) => SizedBox(
                height: 34.h,
                child: Center(child: Text(l)),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Booking card — design unchanged, data source switched to MyBookingItem
// ─────────────────────────────────────────────────────────────────────────────

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onTap});
  final MyBookingItem booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = booking.bookingStatus;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.slate100),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowSm,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          booking.trip.departureCity,
                          style: AppTextStyles.headingSM.copyWith(
                            color: AppColors.slate900,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 14.sp,
                          color: AppColors.slate400,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          booking.trip.arrivalCity,
                          style: AppTextStyles.headingSM.copyWith(
                            color: AppColors.slate900,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                _StatusBadge(status: status),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.calendar_today_outlined,
                  iconColor: AppColors.primary,
                  iconBg: AppColors.primary50,
                  label: context.l10n.booked,
                  value: DateFormat('MMM d, yyyy').format(booking.createdAt),
                ),
                SizedBox(width: 24.w),
                _InfoChip(
                  icon: Icons.inventory_2_outlined,
                  iconColor: AppColors.secondary,
                  iconBg: AppColors.secondary100,
                  label: 'Parcels',
                  value:
                      '${booking.parcelCount} parcel${booking.parcelCount != 1 ? 's' : ''}',
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Divider(height: 1, color: AppColors.slate100),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ref: ${booking.shortRef}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate400,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '€${booking.totalPrice.toInt()}',
                        style: AppTextStyles.headingSM.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13.sp,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Supporting widgets (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: status.bgColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.labelSM.copyWith(
          color: status.color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 14.sp, color: iconColor),
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            ),
            Text(
              value,
              style: AppTextStyles.labelMD.copyWith(
                color: AppColors.slate800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.tab});
  final BookingTab tab;

  @override
  Widget build(BuildContext context) {
    final label = switch (tab) {
      BookingTab.active => 'No active bookings',
      BookingTab.completed => 'No completed bookings yet',
      BookingTab.cancelled => 'No cancelled bookings',
    };
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 52.sp,
            color: AppColors.slate300,
          ),
          SizedBox(height: 14.h),
          Text(
            label,
            style: AppTextStyles.headingSM.copyWith(color: AppColors.slate500),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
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
              'Could not load bookings',
              style:
                  AppTextStyles.headingSM.copyWith(color: AppColors.slate700),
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
