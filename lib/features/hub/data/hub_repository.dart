import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_interceptor.dart';
import '../../../core/utils/result.dart';
import 'hub_api.dart';
import 'models/hub_batch_model.dart';
import 'models/hub_create_request.dart';
import 'models/hub_model.dart';
import 'models/hub_update_request.dart';

class HubRepository {
  const HubRepository(this._api);
  final HubApi _api;

  Future<Result<void>> createHub(CreateHubRequest request) async {
    try {
      await _api.createHub(request);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioError(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<HubListResponse>> getMyHubs() async {
    try {
      final response = await _api.getMyHubs();
      return Success(response);
    } on DioException catch (e) {
      return Failure(_dioError(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<void>> updateHub(
    String hubId,
    UpdateHubRequest request,
  ) async {
    try {
      await _api.updateHub(hubId, request);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioError(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<HubBatchesResponse>> getBatches(
    String hubId, {
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _api.getBatches(hubId, page: page, limit: limit);
      return Success(response);
    } on DioException catch (e) {
      return Failure(_dioError(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  ApiException _dioError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message'] as String?;
      if (msg != null && msg.isNotEmpty) return ApiException(message: msg);
    }
    return ApiException(
      message: e.message ?? 'An unexpected error occurred.',
    );
  }
}

final hubRepositoryProvider = Provider<HubRepository>(
  (ref) => HubRepository(ref.watch(hubApiProvider)),
);
