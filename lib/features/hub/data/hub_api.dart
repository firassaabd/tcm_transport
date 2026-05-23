import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import 'models/hub_batch_model.dart';
import 'models/hub_create_request.dart';
import 'models/hub_model.dart';
import 'models/hub_update_request.dart';

class HubApi {
  const HubApi(this._dio);
  final Dio _dio;

  Future<void> createHub(CreateHubRequest request) async {
    await _dio.post<void>('/hubs', data: request.toJson());
  }

  Future<HubListResponse> getMyHubs() async {
    final response = await _dio.get<Map<String, dynamic>>('/hubs/me');
    return HubListResponse.fromJson(response.data!);
  }

  Future<void> updateHub(String hubId, UpdateHubRequest request) async {
    await _dio.patch<void>('/hubs/$hubId', data: request.toJson());
  }

  Future<HubBatchesResponse> getBatches(
    String hubId, {
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/hubs/$hubId/batches',
      queryParameters: {'bucket': 'ALL', 'page': page, 'limit': limit},
    );
    return HubBatchesResponse.fromJson(response.data!);
  }
}

final hubApiProvider = Provider<HubApi>(
  (ref) => HubApi(ref.watch(dioClientProvider)),
);
