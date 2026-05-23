import 'pickup_stop.dart';
import 'trip_route_phase.dart';

class TripRouting {
  const TripRouting({
    required this.tripId,
    required this.homePickups,
    required this.nearMePickups,
    required this.onRoutePickups,
  });

  final String tripId;
  final List<PickupStop> homePickups;
  final List<PickupStop> nearMePickups;
  final List<PickupStop> onRoutePickups;

  List<PickupStop> get allStops => [
        ...homePickups,
        ...nearMePickups,
        ...onRoutePickups,
      ];

  List<PickupStop> stopsForPhase(TripRoutePhase phase) => switch (phase) {
        TripRoutePhase.home => homePickups,
        TripRoutePhase.nearMe => nearMePickups,
        TripRoutePhase.onRoute => onRoutePickups,
      };
}
