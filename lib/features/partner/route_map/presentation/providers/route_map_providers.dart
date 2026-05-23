import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';

import '../../data/repositories/route_map_repository_impl.dart';
import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';
import '../../domain/entities/trip_routing.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Map mode
// ─────────────────────────────────────────────────────────────────────────────

enum MapMode { normal, drive }

class MapModeNotifier extends Notifier<MapMode> {
  @override
  MapMode build() => MapMode.normal;
  void setMode(MapMode mode) => state = mode;
}

final mapModeProvider =
    NotifierProvider<MapModeNotifier, MapMode>(MapModeNotifier.new);

// ─────────────────────────────────────────────────────────────────────────────
// Active phase
// ─────────────────────────────────────────────────────────────────────────────

class ActivePhaseNotifier extends Notifier<TripRoutePhase> {
  @override
  TripRoutePhase build() => TripRoutePhase.home;
  void setPhase(TripRoutePhase phase) => state = phase;
}

final activePhaseProvider =
    NotifierProvider<ActivePhaseNotifier, TripRoutePhase>(
        ActivePhaseNotifier.new);

// ─────────────────────────────────────────────────────────────────────────────
// Selected stop
// ─────────────────────────────────────────────────────────────────────────────

class SelectedStopNotifier extends Notifier<PickupStop?> {
  @override
  PickupStop? build() => null;
  void select(PickupStop? stop) => state = stop;
}

final selectedStopProvider =
    NotifierProvider<SelectedStopNotifier, PickupStop?>(
        SelectedStopNotifier.new);

// ─────────────────────────────────────────────────────────────────────────────
// Completed stops
// ─────────────────────────────────────────────────────────────────────────────

class CompletedStopsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void markCompleted(String stopId) => state = {...state, stopId};
  void reset() => state = {};
}

final completedStopsProvider =
    NotifierProvider<CompletedStopsNotifier, Set<String>>(
        CompletedStopsNotifier.new);

// ─────────────────────────────────────────────────────────────────────────────
// Driver location
// ─────────────────────────────────────────────────────────────────────────────

final driverLocationProvider = StreamProvider<LatLng>((ref) async* {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever ||
      permission == LocationPermission.denied) {
    throw Exception('location_permission_denied');
  }

  final stream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    ),
  );

  await for (final pos in stream) {
    yield LatLng(pos.latitude, pos.longitude);
  }
});

// ─────────────────────────────────────────────────────────────────────────────
// Trip routing — FutureProvider.family keyed by tripId
// ─────────────────────────────────────────────────────────────────────────────

final tripRoutingProvider =
    FutureProvider.family<TripRouting, String>((ref, tripId) async {
  return ref.watch(routeMapRepositoryProvider).getFullTripRouting(tripId);
});

// ─────────────────────────────────────────────────────────────────────────────
// Custom marker builder — module-level cache keyed by (phase, sequence, done)
// ─────────────────────────────────────────────────────────────────────────────

final _markerCache = <String, BitmapDescriptor>{};

Future<BitmapDescriptor> buildStopMarker({
  required TripRoutePhase phase,
  required int sequence,
  required bool isCompleted,
}) async {
  final key = '${phase.name}_${sequence}_$isCompleted';
  if (_markerCache.containsKey(key)) return _markerCache[key]!;

  const double sz = 96;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  final Color color = isCompleted
      ? AppColors.success
      : switch (phase) {
          TripRoutePhase.home => AppColors.secondary,
          TripRoutePhase.nearMe => AppColors.primary,
          TripRoutePhase.onRoute => AppColors.info,
        };

  const cx = sz / 2;
  const cy = sz * 0.42;
  const r = sz * 0.36;

  // Shadow
  canvas.drawCircle(
    const Offset(cx + 1, cy + 3),
    r,
    Paint()..color = Colors.black.withOpacity(0.20),
  );
  // Fill
  canvas.drawCircle(const Offset(cx, cy), r, Paint()..color = color);
  // White border
  canvas.drawCircle(
    const Offset(cx, cy),
    r,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5,
  );
  // Pin tail
  final tail = Path()
    ..moveTo(cx - 6, cy + r - 2)
    ..lineTo(cx, cy + r + 14)
    ..lineTo(cx + 6, cy + r - 2)
    ..close();
  canvas.drawPath(tail, Paint()..color = color);

  if (isCompleted) {
    final ck = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final cp = Path()
      ..moveTo(cx - 9, cy)
      ..lineTo(cx - 2, cy + 8)
      ..lineTo(cx + 10, cy - 8);
    canvas.drawPath(cp, ck);
  } else {
    final pb = ui.ParagraphBuilder(ui.ParagraphStyle(
      textAlign: TextAlign.center,
      fontSize: r * 0.85,
      fontWeight: ui.FontWeight.w700,
    ))
      ..pushStyle(ui.TextStyle(color: Colors.white))
      ..addText('$sequence');
    final para = pb.build()..layout(ui.ParagraphConstraints(width: r * 2));
    canvas.drawParagraph(para, Offset(cx - r, cy - para.height / 2));
  }

  final pic = recorder.endRecording();
  final img = await pic.toImage(sz.toInt(), sz.toInt());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final descriptor =
      BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  _markerCache[key] = descriptor;
  return descriptor;
}

Future<BitmapDescriptor> buildDriverMarker() async {
  const key = 'driver';
  if (_markerCache.containsKey(key)) return _markerCache[key]!;

  const double sz = 80;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const cx = sz / 2;
  const cy = sz / 2;
  const r = sz * 0.38;

  canvas.drawCircle(
      const Offset(cx + 1, cy + 2), r, Paint()..color = Colors.black.withOpacity(0.18));
  canvas.drawCircle(
      const Offset(cx, cy), r, Paint()..color = AppColors.primary700);
  canvas.drawCircle(
    const Offset(cx, cy),
    r,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4,
  );
  // Simple truck body
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(cx - 14, cy - 7, 20, 11),
      const Radius.circular(2),
    ),
    Paint()..color = Colors.white,
  );
  canvas.drawRect(
      const Rect.fromLTWH(cx + 6, cy - 7, 9, 8), Paint()..color = Colors.white);
  canvas.drawCircle(const Offset(cx - 6, cy + 6), 3, Paint()..color = Colors.white);
  canvas.drawCircle(const Offset(cx + 8, cy + 6), 3, Paint()..color = Colors.white);

  final pic = recorder.endRecording();
  final img = await pic.toImage(sz.toInt(), sz.toInt());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final descriptor =
      BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  _markerCache[key] = descriptor;
  return descriptor;
}

// ─────────────────────────────────────────────────────────────────────────────
// Markers provider
// ─────────────────────────────────────────────────────────────────────────────

final markersProvider =
    FutureProvider.family<Set<Marker>, String>((ref, tripId) async {
  final routing = ref.watch(tripRoutingProvider(tripId)).value;
  if (routing == null) return {};

  final completed = ref.watch(completedStopsProvider);
  final selected = ref.watch(selectedStopProvider);

  final markers = <Marker>{};

  for (final stop in routing.allStops) {
    final icon = await buildStopMarker(
      phase: stop.phase,
      sequence: stop.sequence,
      isCompleted: completed.contains(stop.id),
    );
    markers.add(Marker(
      markerId: MarkerId(stop.id),
      position: LatLng(stop.lat, stop.lng),
      icon: icon,
      zIndex: selected?.id == stop.id ? 3 : 1,
      onTap: () => ref.read(selectedStopProvider.notifier).select(stop),
    ));
  }

  final driverPos = ref.watch(driverLocationProvider).value;
  if (driverPos != null) {
    final driverIcon = await buildDriverMarker();
    markers.add(Marker(
      markerId: const MarkerId('driver'),
      position: driverPos,
      icon: driverIcon,
      zIndex: 10,
    ));
  }

  return markers;
});

// ─────────────────────────────────────────────────────────────────────────────
// Polylines provider — straight-line segments, styled per active phase
// ─────────────────────────────────────────────────────────────────────────────

Color _phaseColor(TripRoutePhase phase) => switch (phase) {
      TripRoutePhase.home => AppColors.secondary,
      TripRoutePhase.nearMe => AppColors.primary,
      TripRoutePhase.onRoute => AppColors.info,
    };

final polylinesProvider =
    Provider.family<Set<Polyline>, String>((ref, tripId) {
  final routing = ref.watch(tripRoutingProvider(tripId)).value;
  if (routing == null) return {};

  final activePhase = ref.watch(activePhaseProvider);
  final polylines = <Polyline>{};

  for (final phase in TripRoutePhase.values) {
    final stops = routing.stopsForPhase(phase);
    if (stops.length < 2) continue;

    final points = stops.map((s) => LatLng(s.lat, s.lng)).toList();
    final isActive = phase == activePhase;
    final color = _phaseColor(phase);

    polylines.add(Polyline(
      polylineId: PolylineId(phase.name),
      points: points,
      color: isActive ? color : color.withOpacity(0.35),
      width: isActive ? 5 : 3,
      patterns:
          isActive ? [] : [PatternItem.dash(20), PatternItem.gap(10)],
      zIndex: isActive ? 2 : 1,
    ));
  }

  return polylines;
});

// ─────────────────────────────────────────────────────────────────────────────
// Camera bounds helper
// ─────────────────────────────────────────────────────────────────────────────

LatLngBounds? boundsForStops(List<PickupStop> stops, {LatLng? extra}) {
  final all = <LatLng>[...stops.map((s) => LatLng(s.lat, s.lng))];
  if (extra != null) all.add(extra);
  if (all.isEmpty) return null;

  double minLat = all.first.latitude;
  double maxLat = all.first.latitude;
  double minLng = all.first.longitude;
  double maxLng = all.first.longitude;

  for (final p in all) {
    minLat = math.min(minLat, p.latitude);
    maxLat = math.max(maxLat, p.latitude);
    minLng = math.min(minLng, p.longitude);
    maxLng = math.max(maxLng, p.longitude);
  }

  if (minLat == maxLat && minLng == maxLng) return null;

  return LatLngBounds(
    southwest: LatLng(minLat, minLng),
    northeast: LatLng(maxLat, maxLng),
  );
}
