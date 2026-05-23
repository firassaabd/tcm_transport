import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/partner/trips/application/trips_controller.dart';
import 'package:tcm_transport/features/partner/trips/data/models/partner_trip_model.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

class MyTripsPage extends ConsumerStatefulWidget {
  const MyTripsPage({super.key});

  @override
  ConsumerState<MyTripsPage> createState() => _MyTripsPageState();
}

class _MyTripsPageState extends ConsumerState<MyTripsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  static const _statuses = [
    TripStatus.active,
    TripStatus.draft,
    TripStatus.inactive,
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _statuses.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<PartnerTrip> _byStatus(List<PartnerTrip> trips, TripStatus s) =>
      trips.where((t) => t.status == s).toList();

  @override
  Widget build(BuildContext context) {
    final tripsState = ref.watch(tripsControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header + tabs ────────────────────────────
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
                    context.l10n.myTrips,
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _SegmentedTabs(controller: _tabCtrl),
                ],
              ),
            ),

            Divider(height: 1, color: AppColors.slate100),

            // ── Body ─────────────────────────────────────
            Expanded(
              child: tripsState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tripsState.error != null
                      ? _ErrorState(
                          message: tripsState.error!,
                          onRetry: () => ref
                              .read(tripsControllerProvider.notifier)
                              .fetchTrips(),
                        )
                      : Stack(
                          children: [
                            TabBarView(
                              controller: _tabCtrl,
                              physics: const BouncingScrollPhysics(),
                              children: _statuses.map((status) {
                                final items =
                                    _byStatus(tripsState.trips, status);
                                if (items.isEmpty) {
                                  return _EmptyState(status: status);
                                }
                                return ListView.separated(
                                  padding: EdgeInsets.fromLTRB(
                                    AppSpacing.pagePadding,
                                    16.h,
                                    AppSpacing.pagePadding,
                                    100.h,
                                  ),
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) =>
                                      SizedBox(height: 14.h),
                                  itemBuilder: (_, i) => _TripCard(
                                    trip: items[i],
                                    onManage: () => context.push(
                                      AppRoutes.createTrip,
                                      extra: items[i],
                                    ),
                                    onCopy: () async {
                                      final result = await ref
                                          .read(tripsControllerProvider.notifier)
                                          .duplicateTrip(items[i].id);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result.success
                                                ? context.l10n.tripDuplicated
                                                : (result.error ?? context.l10n.somethingWentWrong),
                                          ),
                                          backgroundColor: result.success
                                              ? null
                                              : AppColors.error,
                                        ),
                                      );
                                    },
                                    onToggle: () async {
                                      final isInactive =
                                          items[i].status == TripStatus.inactive;
                                      final result = isInactive
                                          ? await ref
                                              .read(tripsControllerProvider.notifier)
                                              .resumeTrip(items[i].id)
                                          : await ref
                                              .read(tripsControllerProvider.notifier)
                                              .holdTrip(items[i].id);
                                      if (!context.mounted) return;
                                      if (!result.success) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              result.error ?? 'An error occurred',
                                            ),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                      }
                                    },
                                    onActivate: () async {
                                      final result = await ref
                                          .read(tripsControllerProvider.notifier)
                                          .publishTrip(items[i].id);
                                      if (!context.mounted) return;
                                      if (!result.success) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              result.error ?? 'An error occurred',
                                            ),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                );
                              }).toList(),
                            ),

                            // ── FAB ──────────────────────────────────
                            Positioned(
                              bottom: 20.h,
                              right: AppSpacing.pagePadding,
                              child: FloatingActionButton(
                                onPressed: () =>
                                    context.push(AppRoutes.createTrip),
                                backgroundColor: AppColors.primary,
                                elevation: 4,
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 28.sp,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error state
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 52.sp, color: AppColors.slate300),
            SizedBox(height: 14.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
              icon: Icon(Icons.refresh_rounded,
                  size: 16.sp, color: AppColors.white),
              label: Text(
                context.l10n.retryAction,
                style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Segmented tab bar
// ─────────────────────────────────────────────────────────────────────────────

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.l10n.statusActive,
      context.l10n.statusDraft,
      context.l10n.statusInactive,
    ];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color.fromARGB(156, 222, 225, 228),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.full),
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
          fontSize: 12.5.sp,
        ),
        unselectedLabelStyle: AppTextStyles.labelMD.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 12.5.sp,
        ),
        padding: EdgeInsets.zero,
        labelPadding: EdgeInsets.zero,
        tabs: labels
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
// Trip card
// ─────────────────────────────────────────────────────────────────────────────

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.onManage,
    required this.onCopy,
    required this.onToggle,
    required this.onActivate,
  });

  final PartnerTrip trip;
  final VoidCallback onManage;
  final Future<void> Function() onCopy;
  final Future<void> Function() onToggle;
  final Future<void> Function() onActivate;

  @override
  Widget build(BuildContext context) {
    final isDraft = trip.status == TripStatus.draft;
    final isInactive = trip.status == TripStatus.inactive;

    return AnimatedOpacity(
      opacity: isInactive ? 0.72 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: isDraft
                ? AppColors.warning.withOpacity(0.35)
                : AppColors.slate100,
            width: isDraft ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowSm,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Row 1: route + status badge + copy ────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        trip.origin,
                        style: AppTextStyles.headingSM.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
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
                      Text(
                        trip.destination,
                        style: AppTextStyles.headingSM.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: trip.status),
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: onCopy,
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.copy_outlined,
                      size: 15.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),

            // ── Stops badges ──────────────────────────────
            if (trip.stops.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Wrap(
                spacing: 6.w,
                children: trip.stops.map((s) => _StopBadge(city: s)).toList(),
              ),
            ],

            SizedBox(height: 10.h),

            // ── Date + shipments ───────────────────────────
            Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 13.sp, color: AppColors.slate400),
                SizedBox(width: 5.w),
                Text(
                  DateFormat('dd MMM yyyy').format(trip.departureDate),
                  style:
                      AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
                ),
                SizedBox(width: 20.w),
                Icon(Icons.inventory_2_outlined,
                    size: 13.sp, color: AppColors.slate400),
                SizedBox(width: 5.w),
                Text(
                  '${trip.shipmentCount} shipment${trip.shipmentCount != 1 ? 's' : ''}',
                  style:
                      AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
                ),
              ],
            ),

            SizedBox(height: 14.h),
            _CapacityBar(trip: trip),
            SizedBox(height: 14.h),

            // ── Action buttons ─────────────────────────────
            if (isDraft)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                          ),
                        ),
                        onPressed: onActivate,
                        child: Text(
                          context.l10n.activate,
                          style: AppTextStyles.buttonMD
                              .copyWith(color: AppColors.white),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(child: _ManageButton(onTap: onManage)),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40.h,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: isInactive
                                ? AppColors.success
                                : AppColors.error.withOpacity(0.50),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                          ),
                        ),
                        onPressed: onToggle,
                        child: Text(
                          isInactive ? context.l10n.activate : context.l10n.deactivate,
                          style: AppTextStyles.buttonMD.copyWith(
                            color:
                                isInactive ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(child: _ManageButton(onTap: onManage)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ManageButton extends StatelessWidget {
  const _ManageButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.slate200),
          backgroundColor: AppColors.slate50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.manage,
              style: AppTextStyles.buttonMD.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 11.sp, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status badge
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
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

// ─────────────────────────────────────────────────────────────────────────────
// Stop badge
// ─────────────────────────────────────────────────────────────────────────────

class _StopBadge extends StatelessWidget {
  const _StopBadge({required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.primary100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_outlined, size: 10.sp, color: AppColors.primary),
          SizedBox(width: 3.w),
          Text(
            'via $city',
            style: AppTextStyles.labelSM.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Capacity bar
// ─────────────────────────────────────────────────────────────────────────────

class _CapacityBar extends StatelessWidget {
  const _CapacityBar({required this.trip});
  final PartnerTrip trip;

  @override
  Widget build(BuildContext context) {
    final pct = trip.fillPercent.clamp(0.0, 1.0);
    final color = trip.barColor;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.capacityLabel,
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
            ),
            Text(
              '${trip.usedCapacityKg.toInt()} / ${trip.totalCapacityKg.toInt()} kg',
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7.h,
            backgroundColor: AppColors.slate100,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        SizedBox(height: 5.h),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${trip.fillPercentInt}% filled',
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state per tab
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.status});
  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    final msg = switch (status) {
      TripStatus.active => context.l10n.noActiveTrips,
      TripStatus.draft => context.l10n.noDrafts,
      TripStatus.inactive => context.l10n.noInactiveTrips,
    };
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.route_outlined, size: 52.sp, color: AppColors.slate300),
          SizedBox(height: 14.h),
          Text(
            msg,
            style: AppTextStyles.headingSM.copyWith(color: AppColors.slate500),
          ),
        ],
      ),
    );
  }
}
