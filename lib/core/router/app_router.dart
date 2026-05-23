import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_list_model.dart';
import 'package:tcm_transport/features/client/bookings/presentation/book_shipment_page.dart';
import 'package:tcm_transport/features/client/bookings/presentation/booking_details_page.dart';
import 'package:tcm_transport/features/client/bookings/presentation/my_booking_page.dart';
import 'package:tcm_transport/features/client/bookings/presentation/payment_success_page.dart';
import 'package:tcm_transport/features/client/bookings/presentation/payment_webview_page.dart';
import 'package:tcm_transport/features/client/bookings/presentation/review_booking_page.dart';
import 'package:tcm_transport/features/client/bookings/presentation/trip_details_page.dart';
import 'package:tcm_transport/features/client/home/data/models/trip_model.dart';
import 'package:tcm_transport/features/client/home/presentation/home_page.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';
import 'package:tcm_transport/features/client/profile/presentation/add_receiver_page.dart';
import 'package:tcm_transport/features/client/profile/presentation/address_book_page.dart'; // shared by client + partner
import 'package:tcm_transport/features/client/profile/presentation/language_page.dart';
import 'package:tcm_transport/features/client/profile/presentation/personal_information_page.dart';
import 'package:tcm_transport/features/client/profile/presentation/profile_page.dart';
import 'package:tcm_transport/features/client/profile/presentation/saved_receiver_page.dart';
import 'package:tcm_transport/features/partner/dashboard/presentation/dashboard_page.dart';
import 'package:tcm_transport/features/partner/route_map/presentation/pages/partner_route_map_page.dart';
import 'package:tcm_transport/features/partner/kyc/presentation/kyc_pending_page.dart';
import 'package:tcm_transport/features/partner/kyc/presentation/upload_docs_page.dart';
import 'package:tcm_transport/features/partner/ledger/presentation/partner_ledger_page.dart';
import 'package:tcm_transport/features/partner/pickups/data/models/pickup_model.dart';
import 'package:tcm_transport/features/partner/pickups/presentation/remaining_pickups_page.dart';
import 'package:tcm_transport/features/partner/pickups/presentation/scan_qr_code_page.dart';
import 'package:tcm_transport/features/partner/trips/presentation/trip_stops_page.dart';
import 'package:tcm_transport/features/partner/profile/presentation/partner_bank_account_page.dart';
import 'package:tcm_transport/features/partner/profile/presentation/partner_kyc_verif_page.dart';
import 'package:tcm_transport/features/partner/profile/presentation/partner_language.dart';
import 'package:tcm_transport/features/partner/pickups/presentation/verify_pickup_page.dart';
import 'package:tcm_transport/features/partner/profile/presentation/partner_personal_infos_page.dart';
import 'package:tcm_transport/features/partner/trips/data/models/partner_trip_model.dart';
import 'package:tcm_transport/features/partner/trips/presentation/my_trips_page.dart';
import 'package:tcm_transport/features/partner/trips/presentation/create_trip_page.dart';
import 'package:tcm_transport/features/partner/profile/presentation/partner_profile_page.dart';

import '../../core/constants/app_constants.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_client_page.dart';
import '../../features/auth/presentation/register_delivery_page.dart';
import '../../features/auth/presentation/select_role_page.dart';
import '../../features/hub/auth/presentation/hub_signup_page.dart';
import '../../features/hub/dashboard/presentation/hub_dashboard_page.dart';
import '../../features/hub/details/presentation/hub_details_page.dart';
import '../../features/hub/inventory/presentation/hub_inventory_page.dart';
import '../../features/hub/profile/presentation/hub_information_page.dart';
import '../../features/hub/profile/presentation/hub_language_page.dart';
import '../../features/auth/presentation/verify_email_code_page.dart';
import '../../features/auth/presentation/verify_otp_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/tab_shell.dart';

part 'app_router.g.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Route constants
// ─────────────────────────────────────────────────────────────────────────────

abstract class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Auth
  static const String login = '/login';
  static const String selectRole = '/select-role';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String verifyEmailCode = '/verify-email-code';
  static const String kycUpload = '/kyc/upload';
  static const String kycPending = '/kyc/pending';

  // Client shell tabs
  static const String clientHome = '/client/home';
  static const String clientSearch = '/client/search';
  static const String clientBookings = '/client/bookings';
  static const String clientProfile = '/client/profile';

  // Client profile sub-pages
  static const String personalInfo = '/client/profile/personal-info';
  static const String savedReceivers = '/client/profile/saved-receivers';
  static const String addReceiver = '/client/profile/add-receiver';
  static const String addressBook = '/client/profile/address-book';
  static const String language = '/client/profile/language';

  // Client booking flow
  static const String bookingDetail = '/client/bookings/detail';
  static const String createBooking = '/client/bookings/create';
  static const String reviewBooking = '/client/bookings/review';
  static const String paymentSuccess = '/client/payment/success';
  static const String paymentWebView = '/client/payment/checkout';

  // Delivery shell tabs
  static const String deliveryDashboard = '/delivery/dashboard';
  static const String deliveryPickups = '/delivery/pickups';
  static const String deliveryTrips = '/delivery/trips';
  static const String deliveryLedger = '/delivery/ledger';
  static const String deliveryProfile = '/delivery/profile';

  // Delivery sub-pages
  static const String partnerPersonalInfo = '/delivery/profile/personal-info';
  static const String partnerAddressBook = '/delivery/profile/address-book';
  static const String partnerBankAccount = '/delivery/profile/bank-account';
  static const String partnerKycDocs = '/delivery/profile/kyc-documents';
  static const String partnerLanguage = '/delivery/profile/language';
  static const String createTrip = '/delivery/trips/create';
  static const String tripStops = '/delivery/trips/stops';
  static const String deliveryTripDetail = '/delivery/trips/:tripId';
  static const String scanPickupQr = '/delivery/pickups/scan';
  static const String verifyPickup = '/delivery/pickups/verify';
  static const String remainingPickups = '/delivery/pickups/remaining';
  static const String partnerRouteMap = '/delivery/route-map/:tripId';

  // Hub
  static const String hubDetails = '/hub/details';
  static const String hubDashboard = '/hub/dashboard';
  static const String hubInventory = '/hub/inventory';
  static const String hubInformation = '/hub/profile/information';
  static const String hubLanguage = '/hub/profile/language';

  // Shared
  static const String notifications = '/notifications';
  static const String ledger = '/ledger';
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab route lists
// ─────────────────────────────────────────────────────────────────────────────

const _clientTabRoutes = [
  AppRoutes.clientHome,
  AppRoutes.clientBookings,
  AppRoutes.clientProfile,
];

const _deliveryTabRoutes = [
  AppRoutes.deliveryDashboard,
  AppRoutes.deliveryPickups,
  AppRoutes.deliveryTrips,
  AppRoutes.deliveryLedger,
  AppRoutes.deliveryProfile,
];

int _tabIndex(String location, List<String> routes) {
  for (var i = 0; i < routes.length; i++) {
    if (location.startsWith(routes[i])) return i;
  }
  return 0;
}

// ─────────────────────────────────────────────────────────────────────────────
// Router
// ─────────────────────────────────────────────────────────────────────────────

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: _globalRedirect,
    routes: [
      // ── Splash / Onboarding ──────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (_, __) => const OnboardingPage(),
      ),

      // ── Auth ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.selectRole,
        name: 'selectRole',
        builder: (_, __) => const SelectRolePage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (_, state) {
          final role = state.uri.queryParameters['role'] ?? '';
          return switch (role) {
            AppConstants.roleDelivery => const RegisterDeliveryPage(),
            AppConstants.roleHub => const HubSignupPage(),
            _ => const RegisterClientPage(),
          };
        },
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        name: 'verifyOtp',
        builder: (_, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final ctx = state.uri.queryParameters['context'] ?? 'reset';
          return VerifyOtpPage(
            email: Uri.decodeComponent(email),
            otpContext: ctx,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.verifyEmailCode,
        name: 'verifyEmailCode',
        builder: (_, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final role = state.uri.queryParameters['role'] ?? 'client';
          return VerifyEmailCodePage(
            email: Uri.decodeComponent(email),
            role: role,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.kycUpload,
        name: 'kycUpload',
        builder: (_, __) => const UploadDocumentsPage(),
      ),
      GoRoute(
        path: AppRoutes.kycPending,
        name: 'kycPending',
        builder: (_, __) => const KycPendingPage(),
      ),

      // ── Booking detail ───────────────────────────────
      GoRoute(
        path: '/client/bookings/detail/:bookingId',
        name: 'bookingDetail',
        builder: (_, state) {
          final booking = state.extra as BookingDetail?;
          if (booking == null) return const Scaffold(body: SizedBox.shrink());
          return BookingDetailPage(booking: booking);
        },
      ),

      // ── Booking flow (no bottom nav) ─────────────────
      GoRoute(
        path: '/client/trips/:tripId',
        name: 'tripDetail',
        builder: (_, state) {
          final trip = state.extra as TripModel?;
          if (trip == null) return const Scaffold(body: SizedBox.shrink());
          return TripDetailPage(trip: trip);
        },
      ),
      GoRoute(
        path: AppRoutes.createBooking,
        name: 'createBooking',
        builder: (_, __) => const BookShipmentPage(),
      ),
      GoRoute(
        path: AppRoutes.reviewBooking,
        name: 'reviewBooking',
        builder: (_, __) => const ReviewBookingPage(),
      ),
      GoRoute(
        path: AppRoutes.paymentSuccess,
        name: 'paymentSuccess',
        builder: (_, state) {
          final args = state.extra as Map<String, dynamic>?;
          final bookingId = args?['bookingId'] as String? ?? '';
          final paymentOption = args?['paymentOption'] as String? ?? 'total';
          return PaymentSuccessPage(
            bookingId: bookingId,
            paymentOption: paymentOption,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paymentWebView,
        name: 'paymentWebView',
        builder: (_, state) {
          final extra = state.extra;
          final String url;
          final String bookingId;
          final String paymentOption;
          if (extra is Map<String, dynamic>) {
            url = extra['url'] as String? ?? '';
            bookingId = extra['bookingId'] as String? ?? '';
            paymentOption = extra['paymentOption'] as String? ?? 'total';
          } else {
            url = extra as String? ?? '';
            bookingId = '';
            paymentOption = 'total';
          }
          return PaymentWebViewPage(
            checkoutUrl: url,
            bookingId: bookingId,
            paymentOption: paymentOption,
          );
        },
      ),

      // ── Client profile sub-pages ─────────────────────
      GoRoute(
        path: AppRoutes.personalInfo,
        name: 'personalInfo',
        builder: (_, __) => const PersonalInformationPage(),
      ),
      GoRoute(
        path: AppRoutes.savedReceivers,
        name: 'savedReceivers',
        builder: (_, __) => const SavedReceiversPage(),
      ),
      GoRoute(
        path: AppRoutes.addReceiver,
        name: 'addReceiver',
        builder: (_, state) => AddReceiverPage(
          recipient: state.extra as Recipient?,
        ),
      ),
      GoRoute(
        path: AppRoutes.addressBook,
        name: 'addressBook',
        builder: (_, __) => const AddressBookPage(),
      ),
      GoRoute(
        path: AppRoutes.language,
        name: 'language',
        builder: (_, __) => const LanguagePage(),
      ),

      // ── Partner profile sub-pages ────────────────────
      GoRoute(
        path: AppRoutes.partnerPersonalInfo,
        name: 'partnerPersonalInfo',
        builder: (_, __) => const PartnerPersonalInfoPage(),
      ),
      GoRoute(
        path: AppRoutes.partnerAddressBook,
        name: 'partnerAddressBook',
        builder: (_, __) => const AddressBookPage(),
      ),
      GoRoute(
        path: AppRoutes.partnerBankAccount,
        name: 'partnerBankAccount',
        builder: (_, __) => const PartnerBankAccountPage(),
      ),
      GoRoute(
        path: AppRoutes.partnerKycDocs,
        name: 'partnerKycDocs',
        builder: (_, __) => const PartnerKycDocumentsPage(),
      ),
      GoRoute(
        path: AppRoutes.partnerLanguage,
        name: 'partnerLanguage',
        builder: (_, __) => const PartnerLanguagePage(),
      ),

      // ── Pickup flow (no bottom nav) ─────────────────
      GoRoute(
        path: AppRoutes.scanPickupQr,
        name: 'scanPickupQr',
        builder: (_, __) => const ScanPickupQrPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyPickup,
        name: 'verifyPickup',
        builder: (_, state) {
          final pickup = state.extra as PickupApiResponse?;
          if (pickup == null) return const Scaffold(body: SizedBox.shrink());
          return VerifyPickupPage(pickup: pickup);
        },
      ),

      // ── Remaining pickups list (no bottom nav) ───────
      GoRoute(
        path: AppRoutes.remainingPickups,
        name: 'remainingPickups',
        builder: (_, state) {
          final tripId = state.extra as String?;
          if (tripId == null || tripId.isEmpty) {
            return const Scaffold(body: SizedBox.shrink());
          }
          return RemainingPickupsPage(tripId: tripId);
        },
      ),

      // ── Route map (no bottom nav) ────────────────────
      GoRoute(
        path: AppRoutes.partnerRouteMap,
        name: 'partnerRouteMap',
        builder: (ctx, s) =>
            PartnerRouteMapPage(tripId: s.pathParameters['tripId']!),
      ),

      // ── Hub ─────────────────────────────────────────
      GoRoute(
        path: AppRoutes.hubDetails,
        name: 'hubDetails',
        builder: (_, _) => const HubDetailsPage(),
      ),
      GoRoute(
        path: AppRoutes.hubDashboard,
        name: 'hubDashboard',
        builder: (_, _) => const HubDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.hubInventory,
        name: 'hubInventory',
        builder: (_, _) => const HubInventoryPage(),
      ),
      GoRoute(
        path: AppRoutes.hubInformation,
        name: 'hubInformation',
        builder: (_, _) => const HubInformationPage(),
      ),
      GoRoute(
        path: AppRoutes.hubLanguage,
        name: 'hubLanguage',
        builder: (_, _) => const HubLanguagePage(),
      ),

      // ── Create / Manage trip (no bottom nav) ─────────
      GoRoute(
        path: AppRoutes.createTrip,
        name: 'createTrip',
        builder: (_, state) {
          final trip = state.extra as PartnerTrip?;
          return CreateTripPage(trip: trip);
        },
      ),
      GoRoute(
        path: AppRoutes.tripStops,
        name: 'tripStops',
        builder: (_, state) {
          final args = state.extra as Map<String, dynamic>?;
          if (args == null) return const Scaffold(body: SizedBox.shrink());
          return TripStopsPage(
            tripId: args['tripId'] as String,
            departureCity: args['departureCity'] as String,
            arrivalCity: args['arrivalCity'] as String,
            isEditing: args['isEditing'] as bool? ?? false,
            initialStops: args['initialStops'] as List<TripStop>? ?? const [],
          );
        },
      ),

      // ── Client Shell — PageView-based tab navigation ──
      ShellRoute(
        builder: (context, state, child) {
          final idx = _tabIndex(state.matchedLocation, _clientTabRoutes);
          return TabShell(
            currentIndex: idx,
            onTabChanged: (i) => context.go(_clientTabRoutes[i]),
            bottomNav: ClientBottomNav(currentLocation: state.matchedLocation),
            pages: const [
              KeepAlivePage(child: ClientHomePage()),
              KeepAlivePage(child: MyBookingsPage()),
              KeepAlivePage(child: ClientProfilePage()),
            ],
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.clientHome,
            name: 'clientHome',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.clientSearch,
            name: 'clientSearch',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.clientBookings,
            name: 'clientBookings',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.clientProfile,
            name: 'clientProfile',
            builder: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),

      // ── Delivery Shell — PageView-based tab navigation ─
      ShellRoute(
        builder: (context, state, child) {
          final idx = _tabIndex(state.matchedLocation, _deliveryTabRoutes);
          return TabShell(
            currentIndex: idx,
            onTabChanged: (i) => context.go(_deliveryTabRoutes[i]),
            bottomNav: DeliveryBottomNav(
              currentLocation: state.matchedLocation,
            ),
            pages: const [
              KeepAlivePage(child: DeliveryDashboardPage()),
              KeepAlivePage(child: ScanPickupQrPage()),
              KeepAlivePage(child: MyTripsPage()),
              KeepAlivePage(child: PartnerLedgerPage()),
              KeepAlivePage(child: DeliveryProfilePage()),
            ],
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.deliveryDashboard,
            name: 'deliveryDashboard',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.deliveryPickups,
            name: 'deliveryPickups',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.deliveryTrips,
            name: 'deliveryTrips',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.deliveryLedger,
            name: 'deliveryLedger',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.deliveryProfile,
            name: 'deliveryProfile',
            builder: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Global redirect
// ─────────────────────────────────────────────────────────────────────────────

Future<String?> _globalRedirect(
  BuildContext context,
  GoRouterState state,
) async {
  final path = state.matchedLocation;

  final isPublic =
      path == AppRoutes.splash ||
      path == AppRoutes.onboarding ||
      path == AppRoutes.login ||
      path == AppRoutes.selectRole ||
      path == AppRoutes.register ||
      path == AppRoutes.forgotPassword ||
      path == AppRoutes.verifyOtp ||
      path == AppRoutes.verifyEmailCode ||
      path == AppRoutes.kycUpload ||
      path == AppRoutes.kycPending ||
      path == AppRoutes.paymentSuccess;

  if (isPublic) return null;

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString(AppConstants.prefAccessToken);
  final isLoggedIn = token != null && token.isNotEmpty;

  if (!isLoggedIn) return AppRoutes.login;
  return null;
}
