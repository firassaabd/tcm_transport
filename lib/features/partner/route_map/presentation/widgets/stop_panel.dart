import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';
import '../providers/route_map_providers.dart';
import 'map_overlay_widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Draggable bottom panel — phase chips + stop list + CTA
// ─────────────────────────────────────────────────────────────────────────────

class StopPanel extends ConsumerWidget {
  const StopPanel({
    super.key,
    required this.tripId,
    required this.scrollController,
    required this.onFinishTrip,
  });

  final String tripId;
  final ScrollController scrollController;
  final VoidCallback onFinishTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routingAsync = ref.watch(tripRoutingProvider(tripId));
    final activePhase = ref.watch(activePhaseProvider);
    final completed = ref.watch(completedStopsProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLg,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle
          SizedBox(height: 10.h),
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
          SizedBox(height: 14.h),

          // Phase chips
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            child: PhaseProgressBar(tripId: tripId),
          ),

          SizedBox(height: 12.h),

          // Scrollable content: stop list + CTA
          Expanded(
            child: routingAsync.when(
              loading: () => const _LoadingShimmer(),
              error: (e, _) => _ErrorState(
                onRetry: () => ref.invalidate(tripRoutingProvider(tripId)),
              ),
              data: (routing) {
                final phaseStops = routing.stopsForPhase(activePhase);
                return ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    0,
                    AppSpacing.pagePadding,
                    20.h,
                  ),
                  children: [
                    if (phaseStops.isEmpty)
                      _EmptyPhase(activePhase: activePhase)
                    else
                      ...phaseStops.map(
                        (stop) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: _StopTile(
                            stop: stop,
                            isCompleted: completed.contains(stop.id),
                            onTap: () => ref
                                .read(selectedStopProvider.notifier)
                                .select(stop),
                          ),
                        ),
                      ),

                    SizedBox(height: 12.h),

                    StartPhaseButton(
                      tripId: tripId,
                      onFinishTrip: onFinishTrip,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual stop tile
// ─────────────────────────────────────────────────────────────────────────────

class _StopTile extends StatelessWidget {
  const _StopTile({
    required this.stop,
    required this.isCompleted,
    required this.onTap,
  });

  final PickupStop stop;
  final bool isCompleted;
  final VoidCallback onTap;

  Color get _color => isCompleted
      ? AppColors.success
      : switch (stop.phase) {
          TripRoutePhase.home => AppColors.secondary,
          TripRoutePhase.nearMe => AppColors.primary,
          TripRoutePhase.onRoute => AppColors.info,
        };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.slate100),
        ),
        child: Row(
          children: [
            Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                color: _color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isCompleted
                    ? Icon(Icons.check_rounded, size: 14.sp, color: _color)
                    : Text(
                        '${stop.sequence}',
                        style: AppTextStyles.labelSM.copyWith(
                          color: _color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.displayName,
                    style: AppTextStyles.labelLG.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (stop.bookingCount > 1)
                    Text(
                      '${stop.bookingCount} bookings',
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate500),
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            if (stop.isBatch)
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'Batch',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            SizedBox(width: 4.w),
            Icon(Icons.chevron_right_rounded,
                size: 16.sp, color: AppColors.slate400),
          ],
        ),
      ),
    );
  }
}

class _EmptyPhase extends StatelessWidget {
  const _EmptyPhase({required this.activePhase});

  final TripRoutePhase activePhase;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 24.h),
      child: Center(
        child: Text(
          context.l10n.noRemainingPickups,
          style:
              AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.mapLoadingError,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onRetry,
            child: Text(context.l10n.retryAction),
          ),
        ],
      ),
    );
  }
}
