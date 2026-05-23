import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import 'hub_repository.dart';
import 'hub_session_provider.dart';
import 'models/hub_batch_model.dart';

/// Fetches page 1 of GET /hubs/{hubId}/batches?bucket=ALL.
///
/// Used by the dashboard to show the first 3 parcels in "Current Inventory".
/// Chains off [hubSessionProvider] so it starts as soon as the hub session
/// resolves — no extra delay when the user lands on the dashboard.
///
/// Invalidate with `ref.invalidate(hubBatchesProvider)` after hub updates.
final hubBatchesProvider = FutureProvider<HubBatchesResponse>((ref) async {
  final session = await ref.watch(hubSessionProvider.future);

  final hubId = session.first?.id;
  if (hubId == null || hubId.isEmpty) {
    throw Exception('No hub associated with this account.');
  }

  final result = await ref.read(hubRepositoryProvider).getBatches(hubId);
  return result.when(
    onSuccess: (data) => data,
    onFailure: (e) => throw Exception(e.message),
  );
});
