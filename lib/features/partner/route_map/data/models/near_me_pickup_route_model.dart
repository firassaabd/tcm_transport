import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';

class NearMePickupItem {
  const NearMePickupItem({
    required this.sequence,
    required this.stopType,
    required this.stopId,
    required this.bookingIds,
    required this.bookingCount,
    required this.action,
    required this.lat,
    required this.lng,
    this.name,
    this.hubName,
    this.city,
    this.country,
    this.batchId,
    this.eta,
  });

  final int sequence;
  final String stopType;
  final String stopId;
  final List<String> bookingIds;
  final int bookingCount;
  final String action;
  final double lat;
  final double lng;
  final String? name;
  final String? hubName;
  final String? city;
  final String? country;
  final String? batchId;
  final DateTime? eta;

  factory NearMePickupItem.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map<String, dynamic>? ?? {};
    final rawIds = (json['bookingIds'] as List?)?.cast<String>() ?? [];
    return NearMePickupItem(
      sequence: (json['sequence'] as num?)?.toInt() ?? 0,
      stopType: json['stopType'] as String? ?? '',
      stopId: json['stopId'] as String? ?? '',
      bookingIds: rawIds,
      bookingCount: (json['bookingCount'] as num?)?.toInt() ?? rawIds.length,
      action: json['action'] as String? ?? '',
      lat: (loc['lat'] as num?)?.toDouble() ?? 0,
      lng: (loc['lng'] as num?)?.toDouble() ?? 0,
      name: json['name'] as String?,
      hubName: json['hubName'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      batchId: json['batchId'] as String?,
      eta: _parseDate(json['eta'] as String?),
    );
  }

  PickupStop toPickupStop() => PickupStop(
        id: stopId,
        phase: TripRoutePhase.nearMe,
        sequence: sequence,
        stopType: _mapStopType(stopType),
        action: _mapAction(action),
        bookingIds: bookingIds,
        bookingCount: bookingCount,
        lat: lat,
        lng: lng,
        name: hubName ?? name,
        city: city,
        country: country,
        batchId: batchId,
        eta: eta,
      );
}

class NearMePickupRouteModel {
  const NearMePickupRouteModel({
    required this.tripId,
    required this.status,
    required this.pickupRoute,
  });

  final String tripId;
  final String status;
  final List<NearMePickupItem> pickupRoute;

  factory NearMePickupRouteModel.fromJson(Map<String, dynamic> json) {
    final rawList =
        (json['pickupRoute'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return NearMePickupRouteModel(
      tripId: json['tripId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      pickupRoute: rawList.map(NearMePickupItem.fromJson).toList(),
    );
  }

  List<PickupStop> toPickupStops() =>
      pickupRoute.map((e) => e.toPickupStop()).toList();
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

DateTime? _parseDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}
