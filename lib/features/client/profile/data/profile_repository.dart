import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tcm_transport/core/network/error_interceptor.dart';
import 'package:tcm_transport/core/utils/result.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/features/client/profile/data/profile_api.dart';

class ProfileRepository {
  const ProfileRepository(this._api);
  final ProfileApi _api;

  Future<Result<void>> updateProfile(ProfileUpdateRequest req) async {
    try {
      await _api.updateProfile(req);
      return const Success(null);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg =
          (data is Map ? data['message'] as String? : null) ??
          e.message ??
          'Failed to update profile.';
      return Failure(ApiException(message: msg));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<UserProfile>> getProfile() async {
    try {
      final profile = await _api.getProfile();
      return Success(profile);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg =
          (data is Map ? data['message'] as String? : null) ??
          e.message ??
          'Failed to load profile.';
      return Failure(ApiException(message: msg));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<void>> addAddress(AddressRequest req) async {
    try {
      await _api.addAddress(req);
      return const Success(null);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg =
          (data is Map ? data['message'] as String? : null) ??
          e.message ??
          'Failed to add address.';
      return Failure(ApiException(message: msg));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<void>> updateAddress(String id, AddressRequest req) async {
    try {
      await _api.updateAddress(id, req);
      return const Success(null);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg =
          (data is Map ? data['message'] as String? : null) ??
          e.message ??
          'Failed to update address.';
      return Failure(ApiException(message: msg));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  Future<Result<void>> deleteAddress(String id) async {
    try {
      await _api.deleteAddress(id);
      return const Success(null);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg =
          (data is Map ? data['message'] as String? : null) ??
          e.message ??
          'Failed to delete address.';
      return Failure(ApiException(message: msg));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  /// Uploads [file] as the user's avatar and returns the new URL.
  Future<Result<String>> uploadAvatar(XFile file) async {
    try {
      final url = await _api.uploadAvatar(file);
      return Success(url);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg =
          (data is Map ? data['message'] as String? : null) ??
          e.message ??
          'Failed to upload avatar.';
      return Failure(ApiException(message: msg));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(profileApiProvider)),
);
