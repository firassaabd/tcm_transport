import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import 'hub_repository.dart';
import 'models/hub_model.dart';

/// Fetches GET /hubs/me and caches for the session lifetime.
/// count == 0 → hub not yet created → show HubDetailsPage form.
/// count >= 1 → hub exists → skip to HubDashboardPage.
///
/// Call `ref.invalidate(hubSessionProvider)` on logout or after create/update.
final hubSessionProvider = FutureProvider<HubListResponse>((ref) async {
  final result = await ref.read(hubRepositoryProvider).getMyHubs();
  return result.when(
    onSuccess: (data) => data,
    onFailure: (e) => throw Exception(e.message),
  );
});
