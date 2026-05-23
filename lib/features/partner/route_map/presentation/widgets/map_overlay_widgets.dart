import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';
import '../providers/route_map_providers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Floating top bar
// ─────────────────────────────────────────────────────────────────────────────

class MapTopBar extends ConsumerWidget {
  const MapTopBar({
    super.key,
    required this.tripId,
    required this.onBack,
  });

  final String tripId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapMode = ref.watch(mapModeProvider);
    final isDrive = mapMode == MapMode.drive;

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMd,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _CircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: onBack,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              context.l10n.routeAndStops,
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
          ),
          _CircleButton(
            icon: isDrive ? Icons.map_outlined : Icons.navigation_rounded,
            color: isDrive ? AppColors.primary50 : AppColors.slate100,
            iconColor: isDrive ? AppColors.primary : AppColors.slate700,
            onTap: () => ref
                .read(mapModeProvider.notifier)
                .setMode(isDrive ? MapMode.normal : MapMode.drive),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: color ?? AppColors.slate100,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 17.sp,
          color: iconColor ?? AppColors.slate700,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drive-mode HUD — next stop info card
// ─────────────────────────────────────────────────────────────────────────────

class DriveModeHud extends ConsumerWidget {
  const DriveModeHud({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routing = ref.watch(tripRoutingProvider(tripId)).value;
    final activePhase = ref.watch(activePhaseProvider);
    final completed = ref.watch(completedStopsProvider);
    final driverPos = ref.watch(driverLocationProvider).value;

    if (routing == null) return const SizedBox.shrink();

    final phaseStops = routing.stopsForPhase(activePhase);
    final nextStop = phaseStops
        .where((s) => !completed.contains(s.id))
        .cast<PickupStop?>()
        .firstOrNull;

    if (nextStop == null) return const SizedBox.shrink();

    double? distanceM;
    if (driverPos != null) {
      distanceM = Geolocator.distanceBetween(
        driverPos.latitude,
        driverPos.longitude,
        nextStop.lat,
        nextStop.lng,
      );
    }

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 0),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.30),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${nextStop.sequence}',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.nextStopLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white70,
                  ),
                ),
                Text(
                  nextStop.displayName,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (distanceM != null) ...[
            SizedBox(width: 8.w),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  context.l10n.distanceLabel,
                  style: AppTextStyles.caption.copyWith(color: Colors.white70),
                ),
                Text(
                  distanceM < 1000
                      ? '${distanceM.toInt()} m'
                      : '${(distanceM / 1000).toStringAsFixed(1)} km',
                  style: AppTextStyles.labelMD.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Recenter FAB
// ─────────────────────────────────────────────────────────────────────────────

class RecenterFab extends StatelessWidget {
  const RecenterFab({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowMd,
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          Icons.my_location_rounded,
          size: 22.sp,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Phase progress chips
// ─────────────────────────────────────────────────────────────────────────────

class PhaseProgressBar extends ConsumerWidget {
  const PhaseProgressBar({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePhase = ref.watch(activePhaseProvider);
    final completed = ref.watch(completedStopsProvider);
    final routing = ref.watch(tripRoutingProvider(tripId)).value;

    return Row(
      children: [
        _PhaseChip(
          label: context.l10n.phaseHome,
          phase: TripRoutePhase.home,
          activePhase: activePhase,
          total: routing?.homePickups.length ?? 0,
          done: routing?.homePickups
                  .where((s) => completed.contains(s.id))
                  .length ??
              0,
          color: AppColors.secondary,
        ),
        SizedBox(width: 8.w),
        _PhaseChip(
          label: context.l10n.phaseNearMe,
          phase: TripRoutePhase.nearMe,
          activePhase: activePhase,
          total: routing?.nearMePickups.length ?? 0,
          done: routing?.nearMePickups
                  .where((s) => completed.contains(s.id))
                  .length ??
              0,
          color: AppColors.primary,
        ),
        SizedBox(width: 8.w),
        _PhaseChip(
          label: context.l10n.phaseOnRoute,
          phase: TripRoutePhase.onRoute,
          activePhase: activePhase,
          total: routing?.onRoutePickups.length ?? 0,
          done: routing?.onRoutePickups
                  .where((s) => completed.contains(s.id))
                  .length ??
              0,
          color: AppColors.info,
        ),
      ],
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({
    required this.label,
    required this.phase,
    required this.activePhase,
    required this.total,
    required this.done,
    required this.color,
  });

  final String label;
  final TripRoutePhase phase;
  final TripRoutePhase activePhase;
  final int total;
  final int done;
  final Color color;

  bool get _isActive => phase == activePhase;
  bool get _isDone => total > 0 && done == total;

  @override
  Widget build(BuildContext context) {
    final bg = _isDone
        ? AppColors.success100
        : _isActive
            ? color.withOpacity(0.12)
            : AppColors.slate100;
    final fg = _isDone
        ? AppColors.success600
        : _isActive
            ? color
            : AppColors.slate500;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 7.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: _isActive && !_isDone
              ? Border.all(color: color, width: 1.5)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isDone)
              Icon(Icons.check_circle_rounded, size: 13.sp, color: fg)
            else
              Text(
                '$done/$total',
                style: AppTextStyles.labelSM.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: fg,
                fontWeight: _isActive ? FontWeight.w600 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Start phase CTA button
// ─────────────────────────────────────────────────────────────────────────────

class StartPhaseButton extends ConsumerWidget {
  const StartPhaseButton({
    super.key,
    required this.tripId,
    required this.onFinishTrip,
  });

  final String tripId;
  final VoidCallback onFinishTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePhase = ref.watch(activePhaseProvider);
    final completed = ref.watch(completedStopsProvider);
    final routing = ref.watch(tripRoutingProvider(tripId)).value;

    if (routing == null) return const SizedBox.shrink();

    final homeAllDone = routing.homePickups.isNotEmpty &&
        routing.homePickups.every((s) => completed.contains(s.id));
    final nearMeAllDone = routing.nearMePickups.isEmpty ||
        routing.nearMePickups.every((s) => completed.contains(s.id));
    final onRouteAllDone = routing.onRoutePickups.isEmpty ||
        routing.onRoutePickups.every((s) => completed.contains(s.id));
    final allDone = homeAllDone && nearMeAllDone && onRouteAllDone;

    if (allDone) {
      return _PhaseBtn(
        label: context.l10n.finishTrip,
        icon: Icons.flag_rounded,
        color: AppColors.success,
        onTap: onFinishTrip,
      );
    }

    return switch (activePhase) {
      TripRoutePhase.home => _PhaseBtn(
          label: context.l10n.startHomePickups,
          icon: Icons.home_rounded,
          color: AppColors.secondary,
          onTap: () => ref.read(mapModeProvider.notifier).setMode(MapMode.drive),
        ),
      TripRoutePhase.nearMe => _PhaseBtn(
          label: context.l10n.startNearMePickups,
          icon: Icons.location_searching_rounded,
          color: AppColors.primary,
          onTap: () => ref.read(mapModeProvider.notifier).setMode(MapMode.drive),
        ),
      TripRoutePhase.onRoute => _PhaseBtn(
          label: context.l10n.startOnRoutePickups,
          icon: Icons.route_rounded,
          color: AppColors.info,
          onTap: () => ref.read(mapModeProvider.notifier).setMode(MapMode.drive),
        ),
    };
  }
}

class _PhaseBtn extends StatelessWidget {
  const _PhaseBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18.sp, color: AppColors.white),
        label: Text(
          label,
          style: AppTextStyles.buttonMD.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// No-location banner
// ─────────────────────────────────────────────────────────────────────────────

class LocationPermissionBanner extends StatelessWidget {
  const LocationPermissionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.error50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.error100),
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_outlined, size: 16.sp, color: AppColors.error),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              context.l10n.enableLocationDescription,
              style:
                  AppTextStyles.bodySM.copyWith(color: AppColors.error600),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => Geolocator.openAppSettings(),
            child: Text(
              context.l10n.enableLocationCta,
              style: AppTextStyles.labelSM.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
