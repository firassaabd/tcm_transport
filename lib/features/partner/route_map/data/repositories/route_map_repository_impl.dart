import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/pickup_stop.dart';
import '../../domain/entities/trip_routing.dart';
import '../../domain/repositories/route_map_repository.dart';
import '../datasources/route_map_remote_datasource.dart';

class RouteMapRepositoryImpl implements RouteMapRepository {
  const RouteMapRepositoryImpl(this._dataSource);
  final RouteMapRemoteDataSource _dataSource;

  @override
  Future<List<PickupStop>> getHomePickupRoute(String tripId) async {
    final model = await _dataSource.getHomePickupRoute(tripId);
    return model.toPickupStops();
  }

  @override
  Future<List<PickupStop>> getNearMePickupRoute(String tripId) async {
    final model = await _dataSource.getNearMePickupRoute(tripId);
    return model.toPickupStops();
  }

  @override
  Future<List<PickupStop>> getOnRoutePickupRoute(String tripId) async {
    final model = await _dataSource.getOnRoutePickupRoute(tripId);
    return model.toPickupStops();
  }

  @override
  Future<TripRouting> getFullTripRouting(String tripId) async {
    final results = await Future.wait([
      getHomePickupRoute(tripId),
      getNearMePickupRoute(tripId),
      getOnRoutePickupRoute(tripId),
    ]);
    return TripRouting(
      tripId: tripId,
      homePickups: results[0],
      nearMePickups: results[1],
      onRoutePickups: results[2],
    );
  }
}

final routeMapRepositoryProvider = Provider<RouteMapRepository>((ref) {
  return RouteMapRepositoryImpl(ref.watch(routeMapRemoteDataSourceProvider));
});
