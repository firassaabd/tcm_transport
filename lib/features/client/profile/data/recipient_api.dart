import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';

class RecipientsApi {
  const RecipientsApi(this._dio);
  final Dio _dio;

  /// GET /client/recipients
  Future<List<Recipient>> getRecipients() async {
    final response = await _dio.get<List<dynamic>>('/client/recipients');
    return (response.data ?? [])
        .map((e) => Recipient.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /client/recipients
  Future<Recipient> addRecipient(RecipientRequest req) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/client/recipients',
      data: req.toJson(),
    );
    return Recipient.fromJson(response.data!);
  }

  /// PATCH /client/recipients/:id
  Future<Recipient> updateRecipient(String id, RecipientRequest req) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/client/recipients/$id',
      data: req.toJson(),
    );
    return Recipient.fromJson(response.data!);
  }

  /// DELETE /client/recipients/:id
  Future<void> deleteRecipient(String id) async {
    await _dio.delete<void>('/client/recipients/$id');
  }
}

final recipientsApiProvider = Provider<RecipientsApi>(
  (ref) => RecipientsApi(ref.watch(dioClientProvider)),
);
