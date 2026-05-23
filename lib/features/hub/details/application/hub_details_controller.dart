import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../data/hub_repository.dart';
import '../../data/models/hub_create_request.dart';

class HubDetailsState {
  const HubDetailsState({
    this.isLoading = false,
    this.errorMessage,
  });

  final bool isLoading;
  final String? errorMessage;

  HubDetailsState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) =>
      HubDetailsState(
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

class HubDetailsController extends Notifier<HubDetailsState> {
  @override
  HubDetailsState build() => const HubDetailsState();

  Future<bool> createHub(CreateHubRequest request) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref.read(hubRepositoryProvider).createHub(request);

    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
      onFailure: (error) {
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return false;
      },
    );
  }
}

final hubDetailsControllerProvider =
    NotifierProvider<HubDetailsController, HubDetailsState>(
  HubDetailsController.new,
);
