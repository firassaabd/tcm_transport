import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../data/hub_repository.dart';
import '../../data/hub_session_provider.dart';
import '../../data/models/hub_update_request.dart';

class HubInformationState {
  const HubInformationState({
    this.isLoading = false,
    this.errorMessage,
  });

  final bool isLoading;
  final String? errorMessage;

  HubInformationState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) =>
      HubInformationState(
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

class HubInformationController extends Notifier<HubInformationState> {
  @override
  HubInformationState build() => const HubInformationState();

  Future<bool> updateHub(String hubId, UpdateHubRequest request) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result =
        await ref.read(hubRepositoryProvider).updateHub(hubId, request);

    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false);
        ref.invalidate(hubSessionProvider);
        return true;
      },
      onFailure: (error) {
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return false;
      },
    );
  }
}

final hubInformationControllerProvider =
    NotifierProvider<HubInformationController, HubInformationState>(
  HubInformationController.new,
);
