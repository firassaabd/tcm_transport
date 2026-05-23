import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─────────────────────────────────────────────────────────────────────────────
// KYC Status — no code generation needed
// ─────────────────────────────────────────────────────────────────────────────

enum KycStatus { approved, pendingReview, rejected }

class PartnerStatusNotifier extends Notifier<KycStatus> {
  @override
  KycStatus build() => KycStatus.approved; // Phase 2: load from session/API

  void onDocumentReplaced() => state = KycStatus.pendingReview;
  void onAdminApproved() => state = KycStatus.approved;
  void onAdminRejected() => state = KycStatus.rejected;

  bool get isBlocked =>
      state == KycStatus.pendingReview || state == KycStatus.rejected;
  bool get isPendingReview => state == KycStatus.pendingReview;
  bool get isApproved => state == KycStatus.approved;

  String get bannerMessage => switch (state) {
    KycStatus.pendingReview =>
      'Your documents are under review. Route management and payout requests '
          'are temporarily disabled. Active deliveries can still be completed.',
    KycStatus.rejected =>
      'Your documents were rejected. Please re-upload valid documents '
          'to restore full access.',
    KycStatus.approved => '',
  };

  String get bannerTitle => switch (state) {
    KycStatus.pendingReview => 'Verification Under Review',
    KycStatus.rejected => 'Documents Rejected',
    KycStatus.approved => '',
  };
}

final partnerStatusProvider =
    NotifierProvider<PartnerStatusNotifier, KycStatus>(
      PartnerStatusNotifier.new,
    );
