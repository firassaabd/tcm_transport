import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';

import '../models/home_pickup_route_model.dart';
import '../models/near_me_pickup_route_model.dart';
import '../models/on_route_pickup_route_model.dart';

abstract class RouteMapRemoteDataSource {
  Future<HomePickupRouteModel> getHomePickupRoute(String tripId);
  Future<NearMePickupRouteModel> getNearMePickupRoute(String tripId);
  Future<OnRoutePickupRouteModel> getOnRoutePickupRoute(String tripId);
}

class RouteMapRemoteDataSourceImpl implements RouteMapRemoteDataSource {
  const RouteMapRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<HomePickupRouteModel> getHomePickupRoute(String tripId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/home-pickup-routing/$tripId',
    );
    return HomePickupRouteModel.fromJson(response.data!);
  }

  @override
  Future<NearMePickupRouteModel> getNearMePickupRoute(String tripId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/near-me-hub-pickup-routing/$tripId',
    );
    return NearMePickupRouteModel.fromJson(response.data!);
  }

  @override
  Future<OnRoutePickupRouteModel> getOnRoutePickupRoute(String tripId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/on-route-pickup-routing/$tripId',
    );
    return OnRoutePickupRouteModel.fromJson(response.data!);
  }
}

final routeMapRemoteDataSourceProvider =
    Provider<RouteMapRemoteDataSource>((ref) {
  return RouteMapRemoteDataSourceImpl(ref.watch(dioClientProvider));
});
