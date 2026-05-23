import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_route_phase.dart';

class HomePickupItem {
  const HomePickupItem({
    required this.sequence,
    required this.bookingId,
    required this.slotId,
    required this.lat,
    required this.lng,
    this.eta,
    this.slotStart,
    this.slotEnd,
    this.pickupLocked = false,
  });

  final int sequence;
  final String bookingId;
  final String slotId;
  final double lat;
  final double lng;
  final DateTime? eta;
  final DateTime? slotStart;
  final DateTime? slotEnd;
  final bool pickupLocked;

  factory HomePickupItem.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map<String, dynamic>? ?? {};
    final commitment = json['commitment'] as Map<String, dynamic>? ?? {};
    return HomePickupItem(
      sequence: (json['sequence'] as num?)?.toInt() ?? 0,
      bookingId: json['bookingId'] as String? ?? '',
      slotId: json['slotId'] as String? ?? '',
      lat: (loc['lat'] as num?)?.toDouble() ?? 0,
      lng: (loc['lng'] as num?)?.toDouble() ?? 0,
      eta: _parseDate(json['eta'] as String?),
      slotStart: _parseDate(commitment['slotStart'] as String?),
      slotEnd: _parseDate(commitment['slotEnd'] as String?),
      pickupLocked: json['pickupLocked'] as bool? ?? false,
    );
  }

  PickupStop toPickupStop() => PickupStop(
        id: bookingId,
        phase: TripRoutePhase.home,
        sequence: sequence,
        stopType: StopType.home,
        action: StopAction.homePickup,
        bookingIds: [bookingId],
        bookingCount: 1,
        lat: lat,
        lng: lng,
        eta: eta,
        slotStart: slotStart,
        slotEnd: slotEnd,
        pickupLocked: pickupLocked,
      );
}

class HomePickupRouteModel {
  const HomePickupRouteModel({
    required this.tripId,
    required this.status,
    required this.pickupRoute,
  });

  final String tripId;
  final String status;
  final List<HomePickupItem> pickupRoute;

  factory HomePickupRouteModel.fromJson(Map<String, dynamic> json) {
    final rawList =
        (json['pickupRoute'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return HomePickupRouteModel(
      tripId: json['tripId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      pickupRoute: rawList.map(HomePickupItem.fromJson).toList(),
    );
  }

  List<PickupStop> toPickupStops() =>
      pickupRoute.map((e) => e.toPickupStop()).toList();
}

DateTime? _parseDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}
