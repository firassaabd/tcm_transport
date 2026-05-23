abstract class AppConstants {
  AppConstants._();

  // ── App ───────────────────────────────────────────
  static const String appName = 'TAMTRAK';

  // ── SharedPreferences Keys ────────────────────────
  // No JWT tokens — API uses server-side sessions (cookies).
  // We persist only the user identity so the app can show
  // the correct shell without a network call on every launch.
  static const String prefUserRole = 'user_role';
  static const String prefUserId = 'user_id';
  static const String prefUserEmail = 'user_email';
  static const String prefOnboardingDone = 'onboarding_done';

  // Kept for backward-compat with router redirect guard;
  // we store userId here so the guard can check "is logged in"
  static const String prefAccessToken = 'user_id'; // alias

  // ── API Roles (as returned by server) ─────────────
  static const String apiRoleClient = 'CLIENT';
  static const String apiRoleTransporter = 'TRANSPORTEUR';
  static const String apiRoleHub = 'HUB_MANAGER';

  // ── App-internal role keys (used in routing) ──────
  static const String roleClient = 'client';
  static const String roleDelivery = 'delivery';
  static const String roleHub = 'hub';

  /// Maps API role string → app internal role string
  static String mapApiRole(String apiRole) => switch (apiRole.toUpperCase()) {
    'CLIENT' => roleClient,
    'TRANSPORTEUR' => roleDelivery,
    'HUB_MANAGER' => roleHub,
    _ => roleClient,
  };

  // ── Pagination ────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int defaultPage = 1;

  // ── File Upload ───────────────────────────────────
  static const int maxFileSizeMB = 10;
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];

  // ── Date Formats ─────────────────────────────────
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';
}
