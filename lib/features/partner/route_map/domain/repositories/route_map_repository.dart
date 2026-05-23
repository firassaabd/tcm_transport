import '../entities/pickup_stop.dart';
import '../entities/trip_routing.dart';

abstract class RouteMapRepository {
  Future<List<PickupStop>> getHomePickupRoute(String tripId);
  Future<List<PickupStop>> getNearMePickupRoute(String tripId);
  Future<List<PickupStop>> getOnRoutePickupRoute(String tripId);
  Future<TripRouting> getFullTripRouting(String tripId);
}
