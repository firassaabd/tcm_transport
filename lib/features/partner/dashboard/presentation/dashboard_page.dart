// ignore_for_file: unused_element_parameter

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/partner/dashboard/data/models/dashboard_model.dart';
import 'package:tcm_transport/features/partner/tracking/tracking_service.dart';
import 'package:tcm_transport/features/partner/pickups/data/remaining_pickups_controller.dart';
import 'package:tcm_transport/features/partner/trips/application/trips_controller.dart';
import 'package:tcm_transport/features/partner/trips/data/models/partner_trip_model.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

class DeliveryDashboardPage extends ConsumerStatefulWidget {
  const DeliveryDashboardPage({super.key});

  @override
  ConsumerState<DeliveryDashboardPage> createState() =>
      _DeliveryDashboardPageState();
}

class _DeliveryDashboardPageState extends ConsumerState<DeliveryDashboardPage> {
  bool _isOnline = false;
  int _activeTripIndex = 0;

  void _onToggleOnline(bool value) {
    setState(() => _isOnline = value);
    final service = ref.read(trackingServiceProvider);

    if (value) {
      service.goOnline();
    } else {
      service.goOffline();
    }
  }

  void _showCustomsPdfDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.picture_as_pdf_outlined,
                size: 18.sp,
                color: const Color(0xFFF59E0B),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                context.l10n.customsPdf,
                style: AppTextStyles.headingSM.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate a customs declaration document for your active trip '
              '(Paris → Tunis, 02 Mar 2026).',
              style: AppTextStyles.bodyMD.copyWith(
                color: AppColors.slate600,
                height: 1.5,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              context.l10n.pdfWillInclude,
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            _PdfBullet(context.l10n.allShipmentDetails),
            _PdfBullet(context.l10n.senderReceiverInfo),
            _PdfBullet(context.l10n.declaredValues),
            _PdfBullet(context.l10n.routeStopsDeparture),
            _PdfBullet(context.l10n.partnerIdentity),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.primary100),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 13.sp,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      'PDF generation uses the pdf package (Phase 2). '
                      'Tap Generate to simulate the flow.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              context.l10n.cancelAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.slate600),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.customsPdfGenerated),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              );
            },
            icon: Icon(
              Icons.download_rounded,
              size: 16.sp,
              color: AppColors.white,
            ),
            label: Text(
              context.l10n.generateAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).asData?.value;
    final tripsState = ref.watch(tripsControllerProvider);
    final pickupsState = ref.watch(remainingPickupsControllerProvider);
    final pagePad = AppSpacing.pagePadding;

    // Pre-fetch remaining pickups for every activated trip as soon as they load.
    ref.listen(tripsControllerProvider.select((s) => s.activatedTrips), (
      _,
      next,
    ) {
      if (next.isEmpty) return;
      final notifier = ref.read(remainingPickupsControllerProvider.notifier);
      for (final trip in next) {
        notifier.fetchRemainingPickups(trip.id);
      }
    });

    // Resolve the trip whose pickups count we currently show.
    final activatedTrips = tripsState.activatedTrips;
    final String? currentTripId = activatedTrips.isEmpty
        ? null
        : activatedTrips[_activeTripIndex.clamp(0, activatedTrips.length - 1)]
              .id;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ────────────────────────────
            SliverToBoxAdapter(
              child: _DashboardHeader(
                partner: kMockPartner,
                isOnline: _isOnline,
                onToggleOnline: _onToggleOnline,
                displayName: profile?.fullName,
                avatarUrl: profile?.avatarUrl,
              ),
            ),

            // ── "Today" label ─────────────────────
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pagePad, 24.h, pagePad, 10.h),
              sliver: SliverToBoxAdapter(
                child: _SectionLabel(label: context.l10n.today),
              ),
            ),

            // ── Active trip(s) — each case is its own sliver so the
            //    carousel can live OUTSIDE the horizontal padding and
            //    bleed all the way to the screen edges.
            if (tripsState.activatedTripsLoading)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: pagePad),
                sliver: SliverToBoxAdapter(child: _ActiveTripSkeleton()),
              )
            else if (tripsState.activatedTripsError != null)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: pagePad),
                sliver: SliverToBoxAdapter(
                  child: _ActiveTripError(
                    onRetry: () => ref
                        .read(tripsControllerProvider.notifier)
                        .getActivatedTrips(),
                  ),
                ),
              )
            else if (tripsState.activatedTrips.isEmpty)
              const SliverToBoxAdapter(child: SizedBox.shrink())
            else if (tripsState.activatedTrips.length == 1)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: pagePad),
                sliver: SliverToBoxAdapter(
                  child: _ActiveTripCard(trip: tripsState.activatedTrips.first),
                ),
              )
            else
              // Full-width carousel — no horizontal padding on sliver
              SliverToBoxAdapter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CarouselSlider.builder(
                      itemCount: tripsState.activatedTrips.length,
                      itemBuilder: (ctx, i, r) => Padding(
                        // Gap between adjacent cards
                        padding: EdgeInsets.only(
                          left: i == 0 ? 16.w : 6.w,
                          right: i == tripsState.activatedTrips.length - 1
                              ? 16.w
                              : 7.w,
                        ),
                        child: _ActiveTripCard(
                          trip: tripsState.activatedTrips[i],
                        ),
                      ),
                      options: CarouselOptions(
                        // Explicit height — prevents the default 16:9
                        // aspect-ratio constraint that causes overflow
                        height: 240.h,
                        // Peek adjacent cards at screen edges
                        viewportFraction: 0.92,
                        enableInfiniteScroll: false,
                        // No extra leading/trailing padding so first/last
                        // card reaches the screen edge naturally
                        padEnds: false,
                        onPageChanged: (i, _) {
                          setState(() => _activeTripIndex = i);
                          if (i < tripsState.activatedTrips.length) {
                            ref
                                .read(
                                  remainingPickupsControllerProvider.notifier,
                                )
                                .fetchRemainingPickups(
                                  tripsState.activatedTrips[i].id,
                                );
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        tripsState.activatedTrips.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(horizontal: 3.w),
                          width: _activeTripIndex == i ? 18.w : 6.w,
                          height: 6.h,
                          decoration: BoxDecoration(
                            color: _activeTripIndex == i
                                ? AppColors.primary
                                : AppColors.slate300,
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Rest of dashboard ──────────────────
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: pagePad),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  SizedBox(height: 24.h),

                  // ── Action Required ──────────────
                  _SectionLabel(label: context.l10n.actionRequired),
                  SizedBox(height: 10.h),
                  _ActionItem(
                    iconData: Icons.inventory_2_outlined,
                    iconColor: AppColors.secondary,
                    iconBg: AppColors.secondary100,
                    title: context.l10n.pendingPickupsLabel(
                      currentTripId != null
                          ? pickupsState.countFor(currentTripId)
                          : 0,
                    ),
                    subtitle:
                        currentTripId != null &&
                            pickupsState.isLoadingFor(currentTripId)
                        ? '…'
                        : 'Tap to view details',
                    onTap: currentTripId != null
                        ? () => context.push(
                            AppRoutes.remainingPickups,
                            extra: currentTripId,
                          )
                        : () {},
                  ),
                  SizedBox(height: 10.h),
                  _ActionItem(
                    iconData: Icons.account_balance_wallet_outlined,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary100,
                    title: context.l10n.payoutPending,
                    subtitle: context.l10n.payoutExpected,
                    onTap: () {},
                  ),
                  SizedBox(height: 10.h),
                  _ActionItem(
                    iconData: Icons.picture_as_pdf_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    iconBg: const Color(0xFFFEF3C7),
                    title: context.l10n.generateCustomsPdfTitle,
                    subtitle: context.l10n.shipmentDeclarations,
                    onTap: () => _showCustomsPdfDialog(context),
                  ),

                  SizedBox(height: 24.h),

                  // ── Earnings ─────────────────────
                  _SectionLabel(label: context.l10n.earningsSection),
                  SizedBox(height: 10.h),
                  _EarningsCard(earnings: kMockEarnings),

                  SizedBox(height: 24.h),

                  // ── Quick Actions ─────────────────
                  _SectionLabel(label: context.l10n.quickActions),
                  SizedBox(height: 10.h),
                  _QuickActionsRow(),

                  SizedBox(height: 24.h),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header — avatar + name + approved badge + online toggle
// ─────────────────────────────────────────────────────────────────────────────

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.partner,
    required this.isOnline,
    required this.onToggleOnline,
    this.displayName,
    this.avatarUrl,
  });

  final DeliveryPartnerProfile partner;
  final bool isOnline;
  final ValueChanged<bool> onToggleOnline;
  final String? displayName;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        16.h,
        AppSpacing.pagePadding,
        4.h,
      ),
      child: Row(
        children: [
          // ── Avatar ──────────────────────────────
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.slate200,
              border: Border.all(
                color: isOnline ? AppColors.success : AppColors.slate300,
                width: 2.5,
              ),
            ),
            child: ClipOval(
              child: avatarUrl != null && avatarUrl!.isNotEmpty
                  ? Image.network(
                      avatarUrl!,
                      width: 50.w,
                      height: 50.w,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, st) => Icon(
                        Icons.person_rounded,
                        size: 30.sp,
                        color: AppColors.slate500,
                      ),
                    )
                  : Icon(
                      Icons.person_rounded,
                      size: 30.sp,
                      color: AppColors.slate500,
                    ),
            ),
          ),

          SizedBox(width: 12.w),

          // ── Name + badge ─────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName ?? partner.name,
                  style: AppTextStyles.headingSM.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                if (partner.isApproved)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 11.sp,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          context.l10n.approved,
                          style: AppTextStyles.labelSM.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ── Online toggle ─────────────────────────
          Column(
            children: [
              Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: isOnline,
                  onChanged: onToggleOnline,
                  activeColor: AppColors.white,
                  activeTrackColor: AppColors.success,
                  inactiveThumbColor: AppColors.white,
                  inactiveTrackColor: AppColors.slate300,
                ),
              ),
              Text(
                isOnline ? context.l10n.online : context.l10n.offline,
                style: AppTextStyles.labelSM.copyWith(
                  color: isOnline ? AppColors.success : AppColors.slate400,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section label
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.labelLG.copyWith(
        color: AppColors.slate500,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Active trip card — "Today" section
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveTripCard extends StatelessWidget {
  const _ActiveTripCard({required this.trip});
  final PartnerTrip trip;

  int get _departsInDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dep = DateTime(
      trip.departureDate.year,
      trip.departureDate.month,
      trip.departureDate.day,
    );
    return dep.difference(today).inDays.clamp(0, 9999);
  }

  @override
  Widget build(BuildContext context) {
    final days = _departsInDays;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all(18.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Route row ────────────────────────────
          Row(
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: Text(
                  trip.origin,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headingLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18.sp,
                  color: AppColors.slate400,
                ),
              ),

              Flexible(
                fit: FlexFit.loose,
                child: Text(
                  trip.destination,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headingLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),

          // ── Departs in N days ─────────────────────
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 14.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 5.w),
              Text(
                days == 1
                    ? context.l10n.departsInDays(days)
                    : context.l10n.departsInDaysPlural(days),
                style: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          // ── Capacity bar ──────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.capacityUsed,
                style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
              ),
              Text(
                '${trip.usedCapacityKg.toInt()} / ${trip.totalCapacityKg.toInt()} kg',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 7.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: trip.fillPercent,
              minHeight: 7.h,
              backgroundColor: AppColors.slate100,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),

          SizedBox(height: 10.h),

          // ── Shipment count ────────────────────────
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 14.sp,
                color: AppColors.slate400,
              ),
              SizedBox(width: 5.w),
              Text(
                context.l10n.shipmentCountLabel(trip.shipmentCount),
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // ── View Route button ─────────────────────
          SizedBox(
            width: double.infinity,
            height: 46.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: () => context.push('/delivery/route-map/${trip.id}'),
              icon: Icon(
                Icons.near_me_rounded,
                size: 16.sp,
                color: AppColors.white,
              ),
              label: Text(
                context.l10n.routeAndStops,
                style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading skeleton for the active trip card
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveTripSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220.h,
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2.5,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error state for the active trip section
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveTripError extends StatelessWidget {
  const _ActiveTripError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.l10n.somethingWentWrong,
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
          ),
          SizedBox(height: 10.h),
          TextButton(
            onPressed: onRetry,
            child: Text(
              context.l10n.retryAction,
              style: AppTextStyles.buttonSM.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Action required row
// ─────────────────────────────────────────────────────────────────────────────

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData iconData;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowSm,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            // Icon square
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(iconData, size: 20.sp, color: iconColor),
            ),
            SizedBox(width: 14.w),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14.sp,
              color: AppColors.slate400,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Earnings card
// ─────────────────────────────────────────────────────────────────────────────

class _EarningsCard extends StatelessWidget {
  const _EarningsCard({required this.earnings});
  final EarningsSummary earnings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Available balance
          Text(
            context.l10n.availableBalance,
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
          ),
          SizedBox(height: 4.h),
          Text(
            earnings.formattedBalance,
            style: AppTextStyles.displayMedium.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),

          SizedBox(height: 16.h),
          Divider(color: AppColors.slate100, height: 1),
          SizedBox(height: 16.h),

          // This month
          Text(
            'This Month',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
          ),
          SizedBox(height: 4.h),
          Text(
            earnings.formattedMonthly,
            style: AppTextStyles.headingLG.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 20.h),

          // Request payout button
          SizedBox(
            width: double.infinity,
            height: 46.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.slate100,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: () {
                // TODO Phase 2: navigate to ledger / payout flow
              },
              child: Text(
                context.l10n.requestPayout,
                style: AppTextStyles.buttonMD.copyWith(
                  color: AppColors.slate800,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PdfBullet extends StatelessWidget {
  const _PdfBullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Row(
        children: [
          Icon(Icons.check_rounded, size: 13.sp, color: AppColors.success),
          SizedBox(width: 6.w),
          Text(
            text,
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate700),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick actions — 3 equal tiles in a row
// ─────────────────────────────────────────────────────────────────────────────

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction(
        icon: Icons.add_rounded,
        label: context.l10n.createTripAction,
        onTap: () {},
      ),
      _QuickAction(
        icon: Icons.qr_code_2_rounded,
        label: context.l10n.scanQrAction,
        onTap: () => context.push(AppRoutes.scanPickupQr),
      ),
      _QuickAction(
        icon: Icons.swap_horiz_rounded,
        label: context.l10n.handoverAction,
        onTap: () {},
      ),
    ];

    return Row(
      children: actions
          .map(
            (a) => Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: _QuickActionTile(action: a),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color; // null = use primary
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});
  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowSm,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(action.icon, size: 22.sp, color: AppColors.primary),
            ),
            SizedBox(height: 10.h),
            Text(
              action.label,
              style: AppTextStyles.labelMD.copyWith(
                color: AppColors.slate700,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
