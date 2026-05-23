import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';
import 'near_me_pickup_route_model.dart';

class OnRoutePickupRouteModel {
  const OnRoutePickupRouteModel({
    required this.tripId,
    required this.status,
    required this.pickupRoute,
  });

  final String tripId;
  final String status;
  final List<NearMePickupItem> pickupRoute;

  factory OnRoutePickupRouteModel.fromJson(Map<String, dynamic> json) {
    final rawList =
        (json['pickupRoute'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return OnRoutePickupRouteModel(
      tripId: json['tripId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      pickupRoute: rawList.map(NearMePickupItem.fromJson).toList(),
    );
  }

  List<PickupStop> toPickupStops() => pickupRoute
      .map((e) => PickupStop(
            id: e.stopId,
            phase: TripRoutePhase.onRoute,
            sequence: e.sequence,
            stopType: _mapStopType(e.stopType),
            action: _mapAction(e.action),
            bookingIds: e.bookingIds,
            bookingCount: e.bookingCount,
            lat: e.lat,
            lng: e.lng,
            name: e.hubName ?? e.name,
            city: e.city,
            country: e.country,
            batchId: e.batchId,
            eta: e.eta,
          ))
      .toList();
}

StopType _mapStopType(String raw) => switch (raw.toUpperCase()) {
      'HUB' => StopType.hub,
      'TRIP_STOP' => StopType.tripStop,
      _ => StopType.tripStop,
    };

StopAction _mapAction(String raw) => switch (raw.toUpperCase()) {
      'PICKUP_BATCH' => StopAction.pickupBatch,
      'PICKUP_AT_TRIP_STOP' => StopAction.pickupAtTripStop,
      _ => StopAction.pickupAtTripStop,
    };
