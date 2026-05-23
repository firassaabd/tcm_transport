import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tcm_transport/core/constants/api_endpoints.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';

class ProfileApi {
  const ProfileApi(this._dio);
  final Dio _dio;

  /// GET /profile/me — works for both CLIENT and TRANSPORTEUR.
  Future<UserProfile> getProfile() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.profile);
    return UserProfile.fromJson(response.data!);
  }

  /// PATCH /profile/me
  Future<void> updateProfile(ProfileUpdateRequest req) async {
    await _dio.patch<void>(ApiEndpoints.profile, data: req.toJson());
  }

  /// POST /profile/addresses
  Future<void> addAddress(AddressRequest req) async {
    await _dio.post<void>(ApiEndpoints.addresses, data: req.toJson());
  }

  /// PATCH /profile/addresses/{id}
  Future<void> updateAddress(String id, AddressRequest req) async {
    await _dio.patch<void>('${ApiEndpoints.addresses}/$id', data: req.toJson());
  }

  /// DELETE /profile/addresses/{id}
  Future<void> deleteAddress(String id) async {
    await _dio.delete<void>('${ApiEndpoints.addresses}/$id');
  }

  /// POST /profile/avatar — multipart/form-data, field name "file".
  /// Returns the new [avatarUrl].
  Future<String> uploadAvatar(XFile file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.name,
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.profileAvatar,
      data: formData,
    );
    return (response.data?['avatarUrl'] as String?) ?? '';
  }
}

final profileApiProvider = Provider<ProfileApi>(
  (ref) => ProfileApi(ref.watch(dioClientProvider)),
);
