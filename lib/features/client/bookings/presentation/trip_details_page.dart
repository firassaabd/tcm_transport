import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_model.dart';
import 'package:tcm_transport/features/client/home/data/models/trip_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../application/booking_controller.dart';
import '../../../../core/l10n/l10n_extension.dart';

class TripDetailPage extends ConsumerWidget {
  const TripDetailPage({super.key, required this.trip});
  final TripModel trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = mockDetailForTrip(trip);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppColors.slate800,
        ),
        title: Text(
          context.l10n.tripDetails,
          style: AppTextStyles.headingSM.copyWith(color: AppColors.slate900),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: 20.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Route title ──────────────────────
                  _RouteHeader(detail: detail),

                  SizedBox(height: 20.h),

                  // ── Pricing + Capacity ──────────────
                  _DetailCard(
                    iconData: Icons.attach_money_rounded,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary50,
                    title: 'Pricing',
                    child: _PricingContent(trip: trip),
                  ),

                  SizedBox(height: 14.h),

                  // ── Estimated Arrival ────────────────
                  _DetailCard(
                    iconData: Icons.access_time_rounded,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary50,
                    title: 'Estimated Arrival',
                    child: _ArrivalContent(detail: detail),
                  ),

                  SizedBox(height: 14.h),

                  // ── Delivery Partner ─────────────────
                  _DetailCard(
                    iconData: Icons.shield_outlined,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary50,
                    title: 'Delivery Partner',
                    child: _PartnerContent(trip: trip),
                  ),

                  SizedBox(height: 14.h),

                  // ── Protected Journey ────────────────
                  _ProtectedJourneyCard(),

                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),

          // ── Sticky CTA ────────────────────────────────
          _StickyBookButton(
            onBook: () {
              ref.read(bookingControllerProvider.notifier).initTrip(trip);
              context.push(AppRoutes.createBooking);
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Route header — "Paris → Tunis" + via + date + capacity chip
// ─────────────────────────────────────────────────────────────────────────────

class _RouteHeader extends StatelessWidget {
  const _RouteHeader({required this.detail});
  final TripDetailData detail;

  @override
  Widget build(BuildContext context) {
    final trip = detail.trip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              trip.origin,
              style: AppTextStyles.displayMedium.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 24.sp,
                color: AppColors.slate400,
              ),
            ),
            Text(
              trip.destination,
              style: AppTextStyles.displayMedium.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (trip.stops.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 4.h,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.route_outlined,
                    size: 13.sp,
                    color: AppColors.slate400,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Stops:',
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              ),
              ...trip.stops.map(
                (s) => Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: AppColors.primary100),
                  ),
                  child: Text(
                    s,
                    style: AppTextStyles.labelSM.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: 10.h),
        // Departure → Arrival inline
        Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 13.sp,
              color: AppColors.slate500,
            ),
            SizedBox(width: 5.w),
            Text(
              DateFormat('MMM d, yyyy').format(trip.departureDate),
              style: AppTextStyles.bodyMD.copyWith(
                color: AppColors.slate700,
                fontWeight: FontWeight.w600,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 12.sp,
                color: AppColors.slate400,
              ),
            ),
            Icon(Icons.flag_outlined, size: 13.sp, color: AppColors.success),
            SizedBox(width: 5.w),
            Text(
              DateFormat('MMM d, yyyy').format(detail.estimatedArrival),
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic detail card shell
// ─────────────────────────────────────────────────────────────────────────────

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.child,
  });

  final IconData iconData;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(iconData, size: 17.sp, color: iconColor),
              ),
              SizedBox(width: 10.w),
              Text(
                title,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card contents
// ─────────────────────────────────────────────────────────────────────────────

class _PricingContent extends StatelessWidget {
  const _PricingContent({required this.trip});
  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Price (left)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Starting from',
                style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
              ),
              SizedBox(height: 4.h),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${trip.currencySymbol}${trip.pricePerKg.toInt()}',
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: '/kg',
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Varies by weight & dimensions',
                style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
              ),
            ],
          ),
        ),

        // Capacity (right) — inline, no badge, no section
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Available',
              style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.luggage_outlined,
                  size: 16.sp,
                  color: AppColors.success,
                ),
                SizedBox(width: 5.w),
                Text(
                  '${trip.capacityKg.toInt()} kg',
                  style: AppTextStyles.headingSM.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionsList extends StatelessWidget {
  const _OptionsList({required this.options});
  final List<String> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options
          .map(
            (o) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16.sp,
                    color: AppColors.success,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    o,
                    style: AppTextStyles.bodyMD.copyWith(
                      color: AppColors.slate700,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ArrivalContent extends StatelessWidget {
  const _ArrivalContent({required this.detail});
  final TripDetailData detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat('MMM d, yyyy').format(detail.estimatedArrival),
          style: AppTextStyles.headingMD.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Approximately ${detail.transitDays} days in transit',
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
        ),
      ],
    );
  }
}

class _PartnerContent extends StatelessWidget {
  const _PartnerContent({required this.trip});
  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = trip.transporteurAvatar;
    print(avatarUrl);

    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.slate200,
              ),
              clipBehavior: Clip.antiAlias,
              child: avatarUrl != null && avatarUrl.isNotEmpty
                  ? Image.network(
                      avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, _) => Icon(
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
            Positioned(
              bottom: 0,
              right: -2,
              child: Container(
                width: 18.w,
                height: 18.w,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 1.5),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 10.sp,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(width: 14.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trip.transporteurName,
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 14.sp,
                  color: AppColors.secondary,
                ),
                SizedBox(width: 4.w),
                Text(
                  trip.transporteurRating.toStringAsFixed(1),
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '  •  ${trip.transporteurTripsDone} trips',
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ProtectedJourneyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primary100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, size: 20.sp, color: AppColors.primary),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Protected Journey',
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.primary700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Your shipment is protected by our comprehensive insurance and real-time tracking system.',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.primary700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyBookButton extends StatelessWidget {
  const _StickyBookButton({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        12.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeightLG,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: onBook,
              child: Text(
                context.l10n.bookShipment,
                style: AppTextStyles.buttonLG.copyWith(color: AppColors.white),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Pay app fees now, shipping cost to delivery partner later',
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
          ),
        ],
      ),
    );
  }
}
