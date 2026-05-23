import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

import '../../domain/entities/trip_route_phase.dart';
import '../providers/route_map_providers.dart';
import '../widgets/map_overlay_widgets.dart';
import '../widgets/stop_panel.dart';
import '../widgets/stop_sheets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Partner Route Map Page — fullscreen Google Maps with draggable stop panel
// ─────────────────────────────────────────────────────────────────────────────

class PartnerRouteMapPage extends ConsumerStatefulWidget {
  const PartnerRouteMapPage({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<PartnerRouteMapPage> createState() =>
      _PartnerRouteMapPageState();
}

class _PartnerRouteMapPageState extends ConsumerState<PartnerRouteMapPage> {
  GoogleMapController? _mapController;
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final ScrollController _listScrollController = ScrollController();

  static const _initialCameraPosition = CameraPosition(
    target: LatLng(36.7538, 3.0588), // Algiers default
    zoom: 10,
  );

  @override
  void dispose() {
    _mapController?.dispose();
    _sheetController.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mapMode = ref.watch(mapModeProvider);
    final isDrive = mapMode == MapMode.drive;
    final selectedStop = ref.watch(selectedStopProvider);
    final markersAsync = ref.watch(markersProvider(widget.tripId));
    final polylines = ref.watch(polylinesProvider(widget.tripId));
    final locationAsync = ref.watch(driverLocationProvider);

    // Auto-advance phase when all stops in current phase are done
    ref.listen(completedStopsProvider, (_, completed) {
      final routing = ref.read(tripRoutingProvider(widget.tripId)).value;
      if (routing == null) return;
      final activePhase = ref.read(activePhaseProvider);
      final phaseStops = routing.stopsForPhase(activePhase);
      if (phaseStops.isNotEmpty &&
          phaseStops.every((s) => completed.contains(s.id))) {
        if (activePhase == TripRoutePhase.home &&
            routing.nearMePickups.isNotEmpty) {
          ref.read(activePhaseProvider.notifier).setPhase(TripRoutePhase.nearMe);
        } else if (activePhase == TripRoutePhase.nearMe &&
            routing.onRoutePickups.isNotEmpty) {
          ref
              .read(activePhaseProvider.notifier)
              .setPhase(TripRoutePhase.onRoute);
        }
      }
    });

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: AppColors.slate100,
        body: Stack(
          children: [
            // ── Full-screen Google Map ──────────────────────────────────────
            GoogleMap(
              initialCameraPosition: _initialCameraPosition,
              onMapCreated: (controller) {
                _mapController = controller;
                _fitCameraToStops();
              },
              markers: markersAsync.value ?? {},
              polylines: polylines,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              compassEnabled: false,
              mapToolbarEnabled: false,
              onTap: (_) =>
                  ref.read(selectedStopProvider.notifier).select(null),
            ),

            // ── Overlay column (top) ────────────────────────────────────────
            SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MapTopBar(
                    tripId: widget.tripId,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  if (isDrive) DriveModeHud(tripId: widget.tripId),
                  if (locationAsync.hasError)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: LocationPermissionBanner(),
                    ),
                ],
              ),
            ),

            // ── Bottom panel (normal mode) or selected-stop sheet ───────────
            if (!isDrive) ...[
              DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: 0.35,
                minChildSize: 0.15,
                maxChildSize: 0.75,
                snap: true,
                snapSizes: const [0.15, 0.35, 0.75],
                builder: (context, scrollController) => StopPanel(
                  tripId: widget.tripId,
                  scrollController: scrollController,
                  onFinishTrip: _showFinishDialog,
                ),
              ),

              // Stop detail sheet (appears above the panel when a stop is tapped)
              if (selectedStop != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: StopDetailSheet(
                      stop: selectedStop,
                      tripId: widget.tripId,
                    ),
                  ),
                ),
            ],

            // ── Recenter FAB ────────────────────────────────────────────────
            Positioned(
              right: 16.w,
              bottom: isDrive ? 24.h : 280.h,
              child: RecenterFab(onTap: _recenter),
            ),
          ],
        ),
      ),
    );
  }

  void _recenter() {
    final pos = ref.read(driverLocationProvider).value;
    if (pos != null) {
      _mapController?.animateCamera(CameraUpdate.newLatLng(pos));
    }
  }

  Future<void> _fitCameraToStops() async {
    try {
      final routing =
          await ref.read(tripRoutingProvider(widget.tripId).future);
      if (!mounted) return;
      final driverPos = ref.read(driverLocationProvider).value;
      final bounds = boundsForStops(routing.allStops, extra: driverPos);
      if (bounds == null) return;
      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80),
      );
    } catch (_) {
      return;
    }
  }

  void _showFinishDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          context.l10n.finishTripQuestion,
          style: AppTextStyles.headingSM.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.slate900,
          ),
        ),
        content: Text(
          context.l10n.finishTripConfirm,
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              context.l10n.cancelAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.slate500),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pop();
            },
            child: Text(
              context.l10n.confirmAction,
              style: AppTextStyles.buttonMD.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
