import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/features/client/home/data/models/trip_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.onBook});

  final TripModel trip;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Row 1: Route title + via badge (tappable) ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _RouteTitleRow(
                    origin: trip.origin,
                    destination: trip.destination,
                  ),
                ),
                if (trip.via != null || trip.stops.isNotEmpty) ...[
                  SizedBox(width: 8.w),
                  _ViaBadge(trip: trip),
                ],
              ],
            ),

            SizedBox(height: 12.h),

            // ── Row 2: Departure → Arrival on same line ─────
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 13.sp,
                  color: AppColors.slate400,
                ),
                SizedBox(width: 5.w),
                Text(
                  DateFormat('MMM d').format(trip.departureDate),
                  style: AppTextStyles.labelMD.copyWith(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 11.sp,
                    color: AppColors.slate300,
                  ),
                ),
                Text(
                  DateFormat('MMM d, yyyy').format(trip.arrivalDate),
                  style: AppTextStyles.labelMD.copyWith(
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),

            SizedBox(height: 8.h),

            // ── Row 3: Capacity chip ─────────────────────────
            Row(
              children: [
                _InfoChip(
                  icon: Icons.luggage_outlined,
                  iconColor: const Color(0xFF10B981),
                  iconBg: const Color(0xFFD1FAE5),
                  label: 'Capacity',
                  value: '${trip.capacityKg.toInt()}kg left',
                ),
              ],
            ),

            SizedBox(height: 14.h),

            // ── Row 4: Price + Book button ───────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Starting from',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate500,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text:
                                '${trip.currencySymbol}${trip.pricePerKg.toInt()}',
                            style: AppTextStyles.displaySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: '/kg',
                            style: AppTextStyles.bodyMD.copyWith(
                              color: AppColors.slate500,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                _BookButton(onTap: onBook),
              ],
            ),

            // ── Row 5: Rating bar at the bottom ─────────────
            if (trip.rating > 0) ...[
              SizedBox(height: 12.h),
              Divider(height: 1, color: AppColors.slate100),
              SizedBox(height: 10.h),
              _RatingRow(rating: trip.rating, reviewCount: trip.reviewCount),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Route title
// ─────────────────────────────────────────────────────────────────────────────

class _RouteTitleRow extends StatelessWidget {
  const _RouteTitleRow({required this.origin, required this.destination});
  final String origin;
  final String destination;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: origin,
            style: AppTextStyles.headingSM.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: '  →  ',
            style: AppTextStyles.headingSM.copyWith(
              color: AppColors.slate400,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: destination,
            style: AppTextStyles.headingSM.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Via badge — tappable → shows all stops popup
// ─────────────────────────────────────────────────────────────────────────────

class _ViaBadge extends StatelessWidget {
  const _ViaBadge({required this.trip});
  final TripModel trip;

  void _showStops(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          'All Stops',
          style: AppTextStyles.headingSM.copyWith(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: trip.allStops.asMap().entries.map((e) {
            final isFirst = e.key == 0;
            final isLast = e.key == trip.allStops.length - 1;
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Row(
                children: [
                  Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      color: isFirst || isLast
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(0.40),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    e.value,
                    style: AppTextStyles.bodyMD.copyWith(
                      color: isFirst || isLast
                          ? AppColors.slate900
                          : AppColors.slate600,
                      fontWeight: isFirst || isLast
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  if (isFirst) ...[
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary50,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'Origin',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if (isLast) ...[
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'Destination',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = trip.via != null
        ? 'via ${trip.via}'
        : 'via ${trip.stops.first}';
    final hasMore = trip.stops.length > 1;

    return GestureDetector(
      onTap: () => _showStops(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: AppColors.primary100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 11.sp,
              color: AppColors.primary,
            ),
            SizedBox(width: 3.w),
            Text(
              label,
              style: AppTextStyles.labelSM.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (hasMore) ...[
              SizedBox(width: 3.w),
              Text(
                '+${trip.stops.length - 1}',
                style: AppTextStyles.labelSM.copyWith(
                  color: AppColors.primary.withOpacity(0.70),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info chip
// ─────────────────────────────────────────────────────────────────────────────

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
        SizedBox(width: 7.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            ),
            SizedBox(height: 1.h),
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

// ─────────────────────────────────────────────────────────────────────────────
// Rating row — bottom of card, below divider
// ─────────────────────────────────────────────────────────────────────────────

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating, required this.reviewCount});
  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    final stars = rating.round().clamp(1, 5);
    return Row(
      children: [
        ...List.generate(
          5,
          (i) => Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 14.sp,
            color: i < stars ? AppColors.secondary : AppColors.slate300,
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          rating.toStringAsFixed(1),
          style: AppTextStyles.labelMD.copyWith(
            color: AppColors.slate800,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          '($reviewCount reviews)',
          style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Book button
// ─────────────────────────────────────────────────────────────────────────────

class _BookButton extends StatelessWidget {
  const _BookButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.28),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Book',
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 5.w),
            Icon(
              Icons.arrow_forward_rounded,
              size: 14.sp,
              color: AppColors.white.withOpacity(0.85),
            ),
          ],
        ),
      ),
    );
  }
}
