abstract class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth ──────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String verifyEmail = '/auth/verify-email';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword =
      '/auth/reset-password'; // POST {token, password}

  // ── Profile ───────────────────────────────────────
  static const String profile = '/profile/me';
  static const String updateProfile = '/profile/me';
  static const String profileAvatar = '/profile/avatar';
  static const String addresses = '/profile/addresses';

  // ── Trips ─────────────────────────────────────────
  static const String trips = '/trips';
  static const String myTrips = '/trips/my';
  static const String searchTrips = '/trips/search';

  // ── Insurance ─────────────────────────────────────
  static const String insurancePlans = '/insurance/plans';

  // ── Bookings ──────────────────────────────────────
  static const String bookings = '/bookings';
  static const String myBookings = '/bookings/my';

  // ── Pickups ───────────────────────────────────────
  static const String pickups = '/pickups';

  // ── Ledger ────────────────────────────────────────
  static const String ledger = '/ledger';

  // ── Notifications ─────────────────────────────────
  static const String notifications = '/notifications';

  // ── Helper ────────────────────────────────────────
  static String withId(String endpoint, String id) =>
      endpoint.replaceFirst('{id}', id);
}
