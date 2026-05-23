import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tcm_transport/core/utils/result.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';

import '../data/profile_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ProfileNotifier — fetches GET /profile/me once and caches it globally.
// ─────────────────────────────────────────────────────────────────────────────

class ProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() => _fetch();

  Future<UserProfile?> _fetch() async {
    final result = await ref.read(profileRepositoryProvider).getProfile();
    return result.when(
      onSuccess: (p) => p,
      onFailure: (e) => throw e, // propagates to AsyncError so the UI shows an error state
    );
  }

  /// Re-fetches the full profile (after login, CRUD operations, etc.).
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  // ── Profile update ────────────────────────────────

  Future<void> updateProfile(ProfileUpdateRequest req) async {
    final result =
        await ref.read(profileRepositoryProvider).updateProfile(req);
    result.when(
      onSuccess: (_) {},
      onFailure: (e) => throw e,
    );
    await refresh();
  }

  // ── Address CRUD ──────────────────────────────────

  Future<void> addAddress(AddressRequest req) async {
    final result = await ref.read(profileRepositoryProvider).addAddress(req);
    result.when(
      onSuccess: (_) {},
      onFailure: (e) => throw e,
    );
    await refresh();
  }

  Future<void> updateAddress(String id, AddressRequest req) async {
    final result =
        await ref.read(profileRepositoryProvider).updateAddress(id, req);
    result.when(
      onSuccess: (_) {},
      onFailure: (e) => throw e,
    );
    await refresh();
  }

  Future<void> deleteAddress(String id) async {
    final result =
        await ref.read(profileRepositoryProvider).deleteAddress(id);
    result.when(
      onSuccess: (_) {},
      onFailure: (e) => throw e,
    );
    await refresh();
  }

  // ── Avatar upload ─────────────────────────────────

  /// Uploads [file] and patches the cached profile with the returned URL.
  /// Returns the new URL on success, throws on failure.
  Future<String> uploadAvatar(XFile file) async {
    final result =
        await ref.read(profileRepositoryProvider).uploadAvatar(file);
    return result.when(
      onSuccess: (newUrl) {
        // Patch in-place — no need to re-fetch the whole profile
        state = state.whenData(
          (profile) => profile?.copyWith(avatarUrl: newUrl),
        );
        return newUrl;
      },
      onFailure: (e) => throw e,
    );
  }
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, UserProfile?>(
  ProfileNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Convenience providers — derived from profileProvider
// ─────────────────────────────────────────────────────────────────────────────

/// Current user's addresses (for both client and partner address book pages)
final userAddressesProvider = Provider<List<UserAddress>>((ref) {
  return ref
      .watch(profileProvider)
      .maybeWhen(data: (p) => p?.user.addresses ?? [], orElse: () => []);
});
