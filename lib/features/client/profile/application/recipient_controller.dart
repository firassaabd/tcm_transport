import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/error_interceptor.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';
import 'package:tcm_transport/features/client/profile/data/recipient_api.dart';

// ─────────────────────────────────────────────────────────────────────────────
// RecipientsNotifier
// ─────────────────────────────────────────────────────────────────────────────

class RecipientsNotifier extends AsyncNotifier<List<Recipient>> {
  @override
  Future<List<Recipient>> build() => _fetch();

  Future<List<Recipient>> _fetch() async {
    try {
      return await ref.read(recipientsApiProvider).getRecipients();
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  /// Calls POST /client/recipients and appends the result to the list.
  Future<void> add(RecipientRequest req) async {
    final created = await ref.read(recipientsApiProvider).addRecipient(req);
    state = AsyncData([...state.value ?? [], created]);
  }

  /// Calls PATCH /client/recipients/:id and replaces the matching entry.
  Future<void> edit(String id, RecipientRequest req) async {
    final updated =
        await ref.read(recipientsApiProvider).updateRecipient(id, req);
    state = AsyncData(
      (state.value ?? []).map((r) => r.id == id ? updated : r).toList(),
    );
  }

  /// Optimistically removes from list, then calls DELETE.
  /// Restores list on failure.
  Future<void> delete(String id) async {
    final previous = state.value ?? [];
    state = AsyncData(previous.where((r) => r.id != id).toList());
    try {
      await ref.read(recipientsApiProvider).deleteRecipient(id);
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    }
  }
}

final recipientsProvider =
    AsyncNotifierProvider<RecipientsNotifier, List<Recipient>>(
      RecipientsNotifier.new,
    );
