import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';

// ─────────────────────────────────────────────────────────────────────────────
// KYC status enum
// ─────────────────────────────────────────────────────────────────────────────

enum KycStatus {
  notStarted,
  pending,
  approved,
  rejected;

  static KycStatus fromString(String? value) => switch (value?.toUpperCase()) {
    'APPROVED' => KycStatus.approved,
    'REJECTED' => KycStatus.rejected,
    'PENDING' => KycStatus.pending,
    'NOT_STARTED' || null => KycStatus.notStarted,
    _ => KycStatus.notStarted,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Repository
// ─────────────────────────────────────────────────────────────────────────────

final kycRepositoryProvider = Provider<KycRepository>(
  (ref) => KycRepository(ref.watch(dioClientProvider)),
);

class KycRepository {
  const KycRepository(this._dio);

  final Dio _dio;

  /// Fetches the partner's current KYC status.
  /// Returns [KycStatus.notStarted] on any non-auth error so the user is
  /// always directed to upload docs rather than being stuck.
  Future<KycStatus> getStatus() async {
    try {
      final response = await _dio.get('/kyc/me');
      final data = response.data;
      final statusStr =
          data is Map ? data['currentKycStatus'] as String? : null;
      return KycStatus.fromString(statusStr);
    } on DioException catch (e) {
      // 404 = record not found → not started yet
      if (e.response?.statusCode == 404) return KycStatus.notStarted;
      rethrow;
    }
  }

  /// Submits KYC documents as multipart/form-data.
  ///
  /// [files] is a map of API field name → file path.
  /// Required fields: idDocument, selfie.
  /// Optional fields: license, insurance, officialCompanyProof.
  Future<void> submitDocuments(Map<String, String> files) async {
    final formData = FormData();

    for (final entry in files.entries) {
      formData.files.add(
        MapEntry(
          entry.key,
          await MultipartFile.fromFile(entry.value),
        ),
      );
    }

    await _dio.post(
      '/kyc/submit',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }
}
