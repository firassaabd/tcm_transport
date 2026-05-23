import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/partner/pickups/data/models/pickup_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────────────────────────

enum _StopType { pickup, delivery, done }

class _RouteStop {
  const _RouteStop({
    required this.id,
    required this.city,
    required this.country,
    required this.address,
    required this.type,
    required this.mapOffset, // fractional 0-1 within the painted area
    this.clientName,
    this.parcelCount = 1,
    this.weightKg = 0,
    this.bookingRef,
  });

  final String id;
  final String city;
  final String country;
  final String address;
  final _StopType type;
  final Offset mapOffset;
  final String? clientName;
  final int parcelCount;
  final double weightKg;
  final String? bookingRef;
}

const _kTripOrigin = 'Paris';
const _kTripDestination = 'Tunis';
const _kDepartureDate = '02 Mar 2026';
const _kTotalShipments = 5;
const _kCapacityUsed = 73.0; // %

// Truck fraction along the route (0 = start, 1 = end) — purely visual
const _kTruckProgress = 0.28;

final _kMockStops = <_RouteStop>[
  _RouteStop(
    id: 's1',
    city: 'Paris',
    country: 'France',
    address: 'Gare de Lyon, Paris',
    type: _StopType.done,
    mapOffset: const Offset(0.18, 0.12),
    clientName: 'Sophie Martin',
    parcelCount: 2,
    weightKg: 8.5,
    bookingRef: 'BK-2026-0211',
  ),
  _RouteStop(
    id: 's2',
    city: 'Lyon',
    country: 'France',
    address: 'Perrache Station, Lyon',
    type: _StopType.pickup,
    mapOffset: const Offset(0.38, 0.30),
    clientName: 'Karim Benali',
    parcelCount: 1,
    weightKg: 4.0,
    bookingRef: 'BK-2026-0247',
  ),
  _RouteStop(
    id: 's3',
    city: 'Marseille',
    country: 'France',
    address: 'Vieux-Port, Marseille',
    type: _StopType.pickup,
    mapOffset: const Offset(0.55, 0.50),
    clientName: 'Amira Chérif',
    parcelCount: 3,
    weightKg: 12.5,
    bookingRef: 'BK-2026-0253',
  ),
  _RouteStop(
    id: 's4',
    city: 'Tunis',
    country: 'Tunisia',
    address: 'Tunis-Carthage International',
    type: _StopType.delivery,
    mapOffset: const Offset(0.78, 0.78),
    clientName: 'Youssef Dridi',
    parcelCount: 2,
    weightKg: 9.0,
    bookingRef: 'BK-2026-0259',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class PartnerRouteMapPage extends StatefulWidget {
  const PartnerRouteMapPage({super.key});

  @override
  State<PartnerRouteMapPage> createState() => _PartnerRouteMapPageState();
}

typedef _FilterTab = String;
const _kFilterAll = 'All';
const _kFilterPickups = 'Pickups';
const _kFilterDeliveries = 'Deliveries';
const _kFilters = [_kFilterAll, _kFilterPickups, _kFilterDeliveries];

class _PartnerRouteMapPageState extends State<PartnerRouteMapPage>
    with TickerProviderStateMixin {
  _FilterTab _activeFilter = _kFilterAll;
  _RouteStop? _selectedStop;
  bool _legendVisible = false;

  // Slight animation on the truck icon
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  List<_RouteStop> get _filteredStops {
    return switch (_activeFilter) {
      _kFilterPickups =>
        _kMockStops.where((s) => s.type == _StopType.pickup).toList(),
      _kFilterDeliveries =>
        _kMockStops.where((s) => s.type == _StopType.delivery).toList(),
      _ => _kMockStops,
    };
  }

  void _onStopTap(_RouteStop stop) {
    setState(() => _selectedStop = stop);
    _showStopSheet(stop);
  }

  void _showStopSheet(_RouteStop stop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StopBottomSheet(
        stop: stop,
        onVerifyPickup: () {
          Navigator.pop(context);
          // Build a minimal PickupApiResponse to pass to VerifyPickupPage
          final mockPickup = PickupApiResponse(
            id: 'pickup_${stop.id}',
            bookingId: stop.bookingRef ?? stop.id,
            status: 'PENDING',
            booking: PickupApiBooking(
              id: stop.bookingRef ?? '',
              recipientSnapshot: {'name': stop.clientName ?? ''},
              trip: {
                'departureCity': _kTripOrigin,
                'arrivalCity': _kTripDestination,
              },
              parcels: List.generate(
                stop.parcelCount,
                (i) => PickupApiParcel(
                  id: 'parcel_${stop.id}_$i',
                  weightKg: stop.weightKg / stop.parcelCount,
                ),
              ),
              client: {'firstName': stop.clientName ?? '', 'lastName': ''},
              totalWeightKg: stop.weightKg,
              remainingAmount: 0,
            ),
            artifacts: const [],
          );
          context.push(AppRoutes.verifyPickup, extra: mockPickup);
        },
      ),
    ).whenComplete(() {
      if (mounted) setState(() => _selectedStop = null);
    });
  }

  void _onFinishTrip() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          context.l10n.finishTripQuestion,
          style: AppTextStyles.headingSM.copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          context.l10n.finishTripConfirm,
          style: AppTextStyles.bodyMD.copyWith(
            color: AppColors.slate600,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              context.l10n.cancelAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.slate600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.tripMarkedComplete),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              );
              context.pop();
            },
            child: Text(
              context.l10n.finishTrip,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: Column(
          children: [
            // ── App Bar ────────────────────────────────
            _MapAppBar(
              onBack: () => context.pop(),
              onLegend: () => setState(() => _legendVisible = !_legendVisible),
            ),

            // ── Trip header ────────────────────────────
            _TripHeaderCard(
              origin: _kTripOrigin,
              destination: _kTripDestination,
              date: _kDepartureDate,
              shipments: _kTotalShipments,
              capacityUsedPct: _kCapacityUsed,
            ),

            SizedBox(height: 8.h),

            // ── Filter tabs ────────────────────────────
            _FilterTabRow(
              filters: _kFilters,
              active: _activeFilter,
              onSelect: (f) => setState(() => _activeFilter = f),
            ),

            SizedBox(height: 6.h),

            // ── Map area (expanded) ────────────────────
            Expanded(
              child: Stack(
                children: [
                  // Map canvas
                  Positioned.fill(
                    child: _SimulatedMap(
                      stops: _filteredStops,
                      allStops: _kMockStops,
                      selectedStop: _selectedStop,
                      truckProgress: _kTruckProgress,
                      pulseAnim: _pulseAnim,
                      onStopTap: _onStopTap,
                    ),
                  ),

                  // Legend overlay
                  if (_legendVisible)
                    Positioned(
                      top: 12.h,
                      right: 12.w,
                      child: _MapLegend(
                        onClose: () => setState(() => _legendVisible = false),
                      ),
                    ),

                  // Recenter FAB
                  Positioned(
                    bottom: 16.h,
                    right: 14.w,
                    child: _RecenterButton(
                      onTap: () {
                        // Simulated re-center — just a visual feedback
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.mapRecentered),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.slate700,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // ── Stop list ─────────────────────────────
            _StopListSection(stops: _filteredStops, onStopTap: _onStopTap),

            // ── Finish Trip button ─────────────────────
            _FinishTripBar(onFinish: _onFinishTrip),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App bar
// ─────────────────────────────────────────────────────────────────────────────

class _MapAppBar extends StatelessWidget {
  const _MapAppBar({required this.onBack, required this.onLegend});

  final VoidCallback onBack;
  final VoidCallback onLegend;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: 10.h,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 18.sp,
                color: AppColors.slate700,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.routeAndStops,
                  style: AppTextStyles.headingSM.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                Text(
                  '$_kTripOrigin → $_kTripDestination',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
          // Legend toggle
          GestureDetector(
            onTap: onLegend,
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.map_outlined,
                size: 18.sp,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip header card
// ─────────────────────────────────────────────────────────────────────────────

class _TripHeaderCard extends StatelessWidget {
  const _TripHeaderCard({
    required this.origin,
    required this.destination,
    required this.date,
    required this.shipments,
    required this.capacityUsedPct,
  });

  final String origin;
  final String destination;
  final String date;
  final int shipments;
  final double capacityUsedPct;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        12.h,
      ),
      child: Row(
        children: [
          // Route
          Expanded(
            child: Row(
              children: [
                _CityPill(label: origin, isOrigin: true),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14.sp,
                    color: AppColors.slate400,
                  ),
                ),
                _CityPill(label: destination, isOrigin: false),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // Meta
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 12.sp,
                    color: AppColors.slate400,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    '$shipments shipments',
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 11.sp,
                    color: AppColors.slate400,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    date,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              // Capacity bar
              SizedBox(
                width: 80.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${capacityUsedPct.toInt()}% used',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate500,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        value: capacityUsedPct / 100,
                        minHeight: 5.h,
                        backgroundColor: AppColors.slate200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CityPill extends StatelessWidget {
  const _CityPill({required this.label, required this.isOrigin});

  final String label;
  final bool isOrigin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isOrigin ? AppColors.primary50 : AppColors.secondary50,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSM.copyWith(
          color: isOrigin ? AppColors.primary700 : AppColors.secondary600,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter tabs
// ─────────────────────────────────────────────────────────────────────────────

class _FilterTabRow extends StatelessWidget {
  const _FilterTabRow({
    required this.filters,
    required this.active,
    required this.onSelect,
  });

  final List<String> filters;
  final String active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        itemCount: filters.length,
        separatorBuilder: (_, idx) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final f = filters[i];
          final isActive = f == active;
          return GestureDetector(
            onTap: () => onSelect(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.slate200,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Text(
                  f,
                  style: AppTextStyles.labelMD.copyWith(
                    color: isActive ? AppColors.white : AppColors.slate600,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Simulated map (CustomPainter + overlaid tap markers)
// ─────────────────────────────────────────────────────────────────────────────

class _SimulatedMap extends StatelessWidget {
  const _SimulatedMap({
    required this.stops,
    required this.allStops,
    required this.selectedStop,
    required this.truckProgress,
    required this.pulseAnim,
    required this.onStopTap,
  });

  final List<_RouteStop> stops;
  final List<_RouteStop> allStops;
  final _RouteStop? selectedStop;
  final double truckProgress;
  final Animation<double> pulseAnim;
  final ValueChanged<_RouteStop> onStopTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            // Canvas background + route line
            Positioned.fill(
              child: CustomPaint(
                painter: _MapPainter(
                  allStops: allStops,
                  canvasSize: Size(w, h),
                ),
              ),
            ),

            // Truck position (animated pulse)
            _buildTruckMarker(w, h),

            // Stop markers (only filtered)
            for (final stop in stops) _buildStopMarker(stop, w, h),
          ],
        );
      },
    );
  }

  Widget _buildStopMarker(_RouteStop stop, double w, double h) {
    const markerW = 40.0;
    const markerH = 68.0; // circle(32) + tail(8) + label(~18) + padding
    final dx = stop.mapOffset.dx * w - markerW / 2;
    final dy = stop.mapOffset.dy * h - markerH;
    final isSelected = selectedStop?.id == stop.id;

    return Positioned(
      left: dx,
      top: dy,
      width: markerW,
      // No fixed height — let the Column size itself to avoid overflow
      child: GestureDetector(
        onTap: () => onStopTap(stop),
        child: AnimatedScale(
          scale: isSelected ? 1.2 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: _StopMarkerWidget(stop: stop, isSelected: isSelected),
        ),
      ),
    );
  }

  Widget _buildTruckMarker(double w, double h) {
    // Interpolate along the polyline of allStops
    final pts = allStops
        .map((s) => Offset(s.mapOffset.dx * w, s.mapOffset.dy * h))
        .toList();
    final totalDist = _polylineLength(pts);
    final targetDist = totalDist * truckProgress;
    final truckPos = _pointAlongPolyline(pts, targetDist);

    const size = 32.0;
    return Positioned(
      left: truckPos.dx - size / 2,
      top: truckPos.dy - size / 2,
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: pulseAnim,
        builder: (_, child) {
          return Transform.scale(scale: pulseAnim.value, child: child);
        },
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.4),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.local_shipping_rounded,
              size: 16.0,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  static double _polylineLength(List<Offset> pts) {
    double d = 0;
    for (var i = 1; i < pts.length; i++) {
      d += (pts[i] - pts[i - 1]).distance;
    }
    return d;
  }

  static Offset _pointAlongPolyline(List<Offset> pts, double target) {
    double acc = 0;
    for (var i = 1; i < pts.length; i++) {
      final seg = (pts[i] - pts[i - 1]).distance;
      if (acc + seg >= target) {
        final t = (target - acc) / seg;
        return Offset.lerp(pts[i - 1], pts[i], t)!;
      }
      acc += seg;
    }
    return pts.last;
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({required this.allStops, required this.canvasSize});

  final List<_RouteStop> allStops;
  final Size canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFDBEAFE), // primary100
          Color(0xFFEFF6FF), // primary50
          Color(0xFFF1F5F9), // slate100
        ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Grid lines (roads simulation)
    _drawGrid(canvas, size);

    // Route line (dashed)
    _drawRoute(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withOpacity(0.6)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Horizontal lines
    for (var y = 0.0; y < size.height; y += size.height / 8) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Vertical lines
    for (var x = 0.0; x < size.width; x += size.width / 6) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  void _drawRoute(Canvas canvas, Size size) {
    if (allStops.isEmpty) return;

    final points = allStops
        .map(
          (s) =>
              Offset(s.mapOffset.dx * size.width, s.mapOffset.dy * size.height),
        )
        .toList();

    // Shadow
    final shadowPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.12)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      // Slightly curved segments
      final prev = points[i - 1];
      final curr = points[i];
      final ctrl = Offset((prev.dx + curr.dx) / 2, prev.dy);
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, curr.dx, curr.dy);
    }
    canvas.drawPath(path, shadowPaint);

    // Main route line (dashed simulation — short segments)
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final metric in path.computeMetrics()) {
      const dashLen = 12.0;
      const gapLen = 6.0;
      double dist = 0;
      while (dist < metric.length) {
        final end = math.min(dist + dashLen, metric.length);
        final extracted = metric.extractPath(dist, end);
        canvas.drawPath(extracted, routePaint);
        dist += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => false;
}

class _StopMarkerWidget extends StatelessWidget {
  const _StopMarkerWidget({required this.stop, required this.isSelected});

  final _RouteStop stop;
  final bool isSelected;

  Color get _color => switch (stop.type) {
    _StopType.done => AppColors.success,
    _StopType.pickup => AppColors.secondary,
    _StopType.delivery => AppColors.primary,
  };

  IconData get _icon => switch (stop.type) {
    _StopType.done => Icons.check_rounded,
    _StopType.pickup => Icons.inventory_2_outlined,
    _StopType.delivery => Icons.place_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _color,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.white,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _color.withOpacity(0.45),
                blurRadius: isSelected ? 14 : 8,
                spreadRadius: isSelected ? 2 : 0,
              ),
            ],
          ),
          child: Icon(_icon, size: 14, color: AppColors.white),
        ),
        // Pin tail
        Container(width: 3, height: 8, color: _color),
        // City label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: AppColors.slate900.withOpacity(0.08),
                blurRadius: 4,
              ),
            ],
          ),
          child: Text(
            stop.city,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Map legend
// ─────────────────────────────────────────────────────────────────────────────

class _MapLegend extends StatelessWidget {
  const _MapLegend({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170.w,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate900.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.mapLegend,
                style: AppTextStyles.labelMD.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Icon(
                  Icons.close_rounded,
                  size: 16.sp,
                  color: AppColors.slate400,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _LegendItem(
            color: AppColors.success,
            icon: Icons.check_rounded,
            label: context.l10n.completedStop,
          ),
          SizedBox(height: 6.h),
          _LegendItem(
            color: AppColors.secondary,
            icon: Icons.inventory_2_outlined,
            label: context.l10n.pendingPickupLabel,
          ),
          SizedBox(height: 6.h),
          _LegendItem(
            color: AppColors.primary,
            icon: Icons.place_rounded,
            label: context.l10n.deliveryPoint,
          ),
          SizedBox(height: 6.h),
          _LegendItem(
            color: AppColors.primary,
            icon: Icons.local_shipping_rounded,
            label: context.l10n.yourPosition,
            isCircle: true,
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
    this.isCircle = false,
  });

  final Color color;
  final IconData icon;
  final String label;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22.w,
          height: 22.w,
          decoration: BoxDecoration(
            color: color,
            shape: isCircle ? BoxShape.circle : BoxShape.circle,
          ),
          child: Icon(icon, size: 11.sp, color: AppColors.white),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate700),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Recenter button
// ─────────────────────────────────────────────────────────────────────────────

class _RecenterButton extends StatelessWidget {
  const _RecenterButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.slate900.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          Icons.my_location_rounded,
          size: 20.sp,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stop list section
// ─────────────────────────────────────────────────────────────────────────────

class _StopListSection extends StatelessWidget {
  const _StopListSection({required this.stops, required this.onStopTap});

  final List<_RouteStop> stops;
  final ValueChanged<_RouteStop> onStopTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      constraints: BoxConstraints(maxHeight: 180.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              12.h,
              AppSpacing.pagePadding,
              6.h,
            ),
            child: Text(
              context.l10n.stopsCount(stops.length),
              style: AppTextStyles.labelMD.copyWith(
                color: AppColors.slate500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.only(
                left: AppSpacing.pagePadding,
                right: AppSpacing.pagePadding,
                bottom: 8.h,
              ),
              itemCount: stops.length,
              separatorBuilder: (_, idx) => SizedBox(height: 6.h),
              itemBuilder: (_, i) => _StopListTile(
                stop: stops[i],
                index: i + 1,
                onTap: () => onStopTap(stops[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StopListTile extends StatelessWidget {
  const _StopListTile({
    required this.stop,
    required this.index,
    required this.onTap,
  });

  final _RouteStop stop;
  final int index;
  final VoidCallback onTap;

  Color get _statusColor => switch (stop.type) {
    _StopType.done => AppColors.success,
    _StopType.pickup => AppColors.secondary,
    _StopType.delivery => AppColors.primary,
  };

  String get _statusLabel => switch (stop.type) {
    _StopType.done => 'Completed',
    _StopType.pickup => 'Pickup',
    _StopType.delivery => 'Delivery',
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
            // Index badge
            Container(
              width: 26.w,
              height: 26.w,
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: AppTextStyles.labelSM.copyWith(
                    color: _statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            // City + address
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.city,
                    style: AppTextStyles.labelLG.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  Text(
                    stop.address,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.slate500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            // Status chip
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                _statusLabel,
                style: AppTextStyles.caption.copyWith(
                  color: _statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 16.sp,
              color: AppColors.slate400,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Finish trip bar
// ─────────────────────────────────────────────────────────────────────────────

class _FinishTripBar extends StatelessWidget {
  const _FinishTripBar({required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        10.h,
        AppSpacing.pagePadding,
        16.h,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          onPressed: onFinish,
          icon: Icon(Icons.flag_rounded, size: 18.sp, color: AppColors.white),
          label: Text(
            context.l10n.finishTrip,
            style: AppTextStyles.buttonMD.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stop bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _StopBottomSheet extends StatelessWidget {
  const _StopBottomSheet({required this.stop, required this.onVerifyPickup});

  final _RouteStop stop;
  final VoidCallback onVerifyPickup;

  Color get _statusColor => switch (stop.type) {
    _StopType.done => AppColors.success,
    _StopType.pickup => AppColors.secondary,
    _StopType.delivery => AppColors.primary,
  };

  String get _statusLabel => switch (stop.type) {
    _StopType.done => 'Completed',
    _StopType.pickup => 'Pending Pickup',
    _StopType.delivery => 'Delivery Point',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          SizedBox(height: 12.h),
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
                // Status + city row
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        _statusLabel,
                        style: AppTextStyles.labelSM.copyWith(
                          color: _statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      stop.city,
                      style: AppTextStyles.headingSM.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      '· ${stop.country}',
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12.h),
                Divider(color: AppColors.slate100),
                SizedBox(height: 12.h),

                // Details grid
                _DetailRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Client',
                  value: stop.clientName ?? '—',
                ),
                SizedBox(height: 8.h),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: stop.address,
                ),
                SizedBox(height: 8.h),
                _DetailRow(
                  icon: Icons.inventory_2_outlined,
                  label: 'Parcels',
                  value:
                      '${stop.parcelCount} parcel${stop.parcelCount != 1 ? 's' : ''} · ${stop.weightKg} kg',
                ),
                if (stop.bookingRef != null) ...[
                  SizedBox(height: 8.h),
                  _DetailRow(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Booking',
                    value: stop.bookingRef!,
                  ),
                ],

                SizedBox(height: 20.h),

                // Action buttons
                if (stop.type == _StopType.pickup)
                  SizedBox(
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
                      onPressed: onVerifyPickup,
                      icon: Icon(
                        Icons.qr_code_scanner_rounded,
                        size: 18.sp,
                        color: AppColors.white,
                      ),
                      label: Text(
                        context.l10n.verifyPickup,
                        style: AppTextStyles.buttonMD.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                if (stop.type == _StopType.delivery)
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Delivery confirmation — Phase 2',
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.done_all_rounded,
                        size: 18.sp,
                        color: AppColors.white,
                      ),
                      label: Text(
                        context.l10n.confirmDelivery,
                        style: AppTextStyles.buttonMD.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                if (stop.type == _StopType.done)
                  Container(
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
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18.sp,
                          color: AppColors.success,
                        ),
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
                  ),

                SizedBox(height: 8.h),
              ],
            ),
          ),
        ],
      ),
    );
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
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate500,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
