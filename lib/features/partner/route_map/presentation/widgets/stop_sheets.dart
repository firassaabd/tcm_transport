import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/partner/pickups/data/models/pickup_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';
import '../providers/route_map_providers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Stop detail bottom sheet — shown when a marker is tapped
// ─────────────────────────────────────────────────────────────────────────────

class StopDetailSheet extends ConsumerWidget {
  const StopDetailSheet({
    super.key,
    required this.stop,
    required this.tripId,
  });

  final PickupStop stop;
  final String tripId;

  Color get _phaseColor => switch (stop.phase) {
        TripRoutePhase.home => AppColors.secondary,
        TripRoutePhase.nearMe => AppColors.primary,
        TripRoutePhase.onRoute => AppColors.info,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(completedStopsProvider);
    final isCompleted = completed.contains(stop.id);

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          // Handle
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.slate200,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Phase badge + sequence
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: _phaseColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        _phaseLabel(context, stop.phase),
                        style: AppTextStyles.labelSM.copyWith(
                          color: _phaseColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      width: 24.w,
                      height: 24.w,
                      decoration: BoxDecoration(
                        color: _phaseColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${stop.sequence}',
                          style: AppTextStyles.labelSM.copyWith(
                            color: _phaseColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isCompleted)
                      Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 14.sp, color: AppColors.success),
                          SizedBox(width: 4.w),
                          Text(
                            context.l10n.phaseCompleted,
                            style: AppTextStyles.labelSM.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                SizedBox(height: 12.h),

                // Stop name/id
                Text(
                  stop.displayName,
                  style: AppTextStyles.headingSM.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),

                if (stop.city != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    '${stop.city}${stop.country != null ? ', ${stop.country}' : ''}',
                    style: AppTextStyles.bodyMD.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),
                ],

                SizedBox(height: 12.h),
                Divider(color: AppColors.slate100),
                SizedBox(height: 12.h),

                // Booking count
                _DetailRow(
                  icon: Icons.inventory_2_outlined,
                  label: context.l10n.parcelsSection,
                  value: context.l10n.bookingsInBatch(stop.bookingCount),
                ),

                if (stop.eta != null) ...[
                  SizedBox(height: 8.h),
                  _DetailRow(
                    icon: Icons.access_time_rounded,
                    label: context.l10n.etaLabel,
                    value: _formatTime(stop.eta!),
                  ),
                ],

                if (stop.slotStart != null && stop.slotEnd != null) ...[
                  SizedBox(height: 8.h),
                  _DetailRow(
                    icon: Icons.schedule_rounded,
                    label: 'Slot',
                    value:
                        '${_formatTime(stop.slotStart!)} – ${_formatTime(stop.slotEnd!)}',
                  ),
                ],

                SizedBox(height: 20.h),

                // Booking IDs list (batch) or single verify button
                if (stop.isBatch)
                  _BatchBookingList(stop: stop, tripId: tripId)
                else if (!isCompleted)
                  _VerifyButton(stop: stop, tripId: tripId)
                else
                  _CompletedBadge(),

                SizedBox(height: 12.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _phaseLabel(BuildContext ctx, TripRoutePhase phase) => switch (phase) {
        TripRoutePhase.home => ctx.l10n.phaseHome,
        TripRoutePhase.nearMe => ctx.l10n.phaseNearMe,
        TripRoutePhase.onRoute => ctx.l10n.phaseOnRoute,
      };

  String _formatTime(DateTime dt) {
    final h = dt.toLocal().hour.toString().padLeft(2, '0');
    final m = dt.toLocal().minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14.sp, color: AppColors.slate400),
        SizedBox(width: 8.w),
        Expanded(
          child: RichText(
            text: TextSpan(children: [
              TextSpan(
                text: '$label: ',
                style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
              ),
              TextSpan(
                text: value,
                style: AppTextStyles.bodySM.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _VerifyButton extends ConsumerWidget {
  const _VerifyButton({required this.stop, required this.tripId});

  final PickupStop stop;
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
        onPressed: () {
          Navigator.pop(context);
          // Build a minimal PickupApiResponse to pass to VerifyPickupPage
          final bookingId =
              stop.bookingIds.isNotEmpty ? stop.bookingIds.first : stop.id;
          final mockPickup = PickupApiResponse(
            id: 'pickup_${stop.id}',
            bookingId: bookingId,
            status: 'PENDING',
            booking: PickupApiBooking(
              id: bookingId,
              recipientSnapshot: {},
              trip: {},
              parcels: [],
              client: {},
              remainingAmount: 0,
            ),
            artifacts: const [],
          );
          context.push(AppRoutes.verifyPickup, extra: mockPickup);
        },
        icon: Icon(Icons.qr_code_scanner_rounded,
            size: 18.sp, color: AppColors.white),
        label: Text(
          context.l10n.verifyPickup,
          style: AppTextStyles.buttonMD.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _BatchBookingList extends ConsumerWidget {
  const _BatchBookingList({required this.stop, required this.tripId});

  final PickupStop stop;
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.batchPickupTitle,
          style: AppTextStyles.labelMD.copyWith(
            color: AppColors.slate700,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        ...stop.bookingIds.asMap().entries.map((entry) {
          final idx = entry.key;
          final bookingId = entry.value;
          final shortRef = bookingId.split('-').first.toUpperCase();
          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                final mockPickup = PickupApiResponse(
                  id: 'pickup_${stop.id}_$idx',
                  bookingId: bookingId,
                  status: 'PENDING',
                  booking: PickupApiBooking(
                    id: bookingId,
                    recipientSnapshot: {},
                    trip: {},
                    parcels: [],
                    client: {},
                    remainingAmount: 0,
                  ),
                  artifacts: const [],
                );
                context.push(AppRoutes.verifyPickup, extra: mockPickup);
              },
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: AppColors.primary100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${idx + 1}',
                          style: AppTextStyles.labelSM.copyWith(
                            color: AppColors.primary700,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        shortRef,
                        style: AppTextStyles.labelMD.copyWith(
                          color: AppColors.slate800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.qr_code_scanner_rounded,
                        size: 16.sp, color: AppColors.slate400),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CompletedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        color: AppColors.success50,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.success100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 18.sp, color: AppColors.success),
          SizedBox(width: 8.w),
          Text(
            context.l10n.stopCompleted,
            style: AppTextStyles.buttonMD.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
