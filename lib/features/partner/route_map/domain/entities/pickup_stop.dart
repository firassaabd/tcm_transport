import 'trip_route_phase.dart';

enum StopType { home, hub, tripStop }

enum StopAction { homePickup, pickupAtTripStop, pickupBatch }

class PickupStop {
  const PickupStop({
    required this.id,
    required this.phase,
    required this.sequence,
    required this.stopType,
    required this.action,
    required this.bookingIds,
    required this.bookingCount,
    required this.lat,
    required this.lng,
    this.name,
    this.city,
    this.country,
    this.eta,
    this.slotStart,
    this.slotEnd,
    this.batchId,
    this.pickupLocked = false,
  });

  final String id;
  final TripRoutePhase phase;
  final int sequence;
  final StopType stopType;
  final StopAction action;
  final List<String> bookingIds;
  final int bookingCount;
  final double lat;
  final double lng;
  final String? name;
  final String? city;
  final String? country;
  final DateTime? eta;
  final DateTime? slotStart;
  final DateTime? slotEnd;
  final String? batchId;
  final bool pickupLocked;

  bool get isBatch => bookingIds.length > 1;

  String get displayName =>
      name ?? (bookingIds.isNotEmpty ? bookingIds.first.split('-').first.toUpperCase() : id);
}
