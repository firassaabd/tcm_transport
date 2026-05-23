import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/constants/api_endpoints.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/client/bookings/data/logistics_options_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_model.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';

// ── Request ───────────────────────────────────────────────────────────────────

class CreateBookingRequest {
  const CreateBookingRequest({
    // ── Required ──────────────────────────────────────
    required this.tripId,
    required this.parcels,
    required this.pickupOption,
    required this.recipientId,
    required this.pickupLat,
    required this.pickupLng,
    required this.deliveryLat,
    required this.deliveryLng,
    // ── Optional ──────────────────────────────────────
    this.deliveryOption,
    this.pickupDistanceKm,
    this.deliveryDistanceKm,
    this.insurancePlanId,
    this.insurancePremium,
    this.couponCode,
    this.pickupAddressId,
    this.deliveryAddressId,
    this.recipientSnapshot,
    this.note,
  });

  // Required
  final String tripId;
  final List<ParcelEntry> parcels;
  final String pickupOption;
  final String recipientId;
  final double pickupLat;
  final double pickupLng;
  final double deliveryLat;
  final double deliveryLng;

  // Optional
  final String? deliveryOption;
  final double? pickupDistanceKm;
  final double? deliveryDistanceKm;
  final String? insurancePlanId;
  final double? insurancePremium;
  final String? couponCode;
  final String? pickupAddressId;
  final String? deliveryAddressId;
  final Recipient? recipientSnapshot;
  final String? note;

  static const _customsItems = [
    {'name': 'Clothes', 'quantity': 2, 'value': 50, 'hsCode': '200811'},
  ];

  Map<String, dynamic> toJson() {
    final parcelList = parcels.map((p) {
      final map = <String, dynamic>{
        'weightKg': p.weightKg,
        if (p.lengthCm != null) 'lengthCm': p.lengthCm,
        if (p.widthCm != null) 'widthCm': p.widthCm,
        if (p.heightCm != null) 'heightCm': p.heightCm,
        if (p.estimatedValue != null) 'estimatedValue': p.estimatedValue,
        'customsItems': _customsItems,
      };
      return map;
    }).toList();

    final body = <String, dynamic>{
      // ── Required fields ───────────────────────────
      'tripId': tripId,
      'parcels': parcelList,
      'pickupOption': pickupOption,
      'recipientId': recipientId,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'deliveryLat': deliveryLat,
      'deliveryLng': deliveryLng,
    };

    // ── Optional fields — only added when present ──
    if (deliveryOption != null) body['deliveryOption'] = deliveryOption;
    if (pickupDistanceKm != null) body['pickupDistanceKm'] = pickupDistanceKm;
    if (deliveryDistanceKm != null) {
      body['deliveryDistanceKm'] = deliveryDistanceKm;
    }
    if (insurancePlanId != null) {
      // Sum all per-parcel estimated values declared by the client.
      final totalDeclaredValue = parcels.fold<double>(
        0,
        (sum, p) => sum + (p.estimatedValue ?? 0),
      );
      body['insurance'] = {
        'planId': insurancePlanId,
        if (totalDeclaredValue > 0) 'declaredValue': totalDeclaredValue,
      };
    }
    if (couponCode != null && couponCode!.isNotEmpty) {
      body['couponCode'] = couponCode;
    }
    if (pickupAddressId != null && pickupAddressId!.isNotEmpty) {
      body['pickupAddressId'] = pickupAddressId;
    }
    if (deliveryAddressId != null && deliveryAddressId!.isNotEmpty) {
      body['deliveryAddressId'] = deliveryAddressId;
    }
    if (recipientSnapshot != null) {
      final r = recipientSnapshot!;
      final snapshot = <String, dynamic>{
        'name': '${r.firstName} ${r.lastName}'.trim(),
        'phone': r.phone,
        'address': r.address,
        'city': r.city,
        'country': r.country,
      };
      if (r.email != null && r.email!.isNotEmpty) {
        snapshot['email'] = r.email;
      }
      if (r.postalCode != null && r.postalCode!.isNotEmpty) {
        snapshot['postalCode'] = r.postalCode;
      }
      body['recipientSnapshot'] = snapshot;
    }
    if (note != null && note!.isNotEmpty) body['note'] = note;

    return body;
  }
}

// ── API ───────────────────────────────────────────────────────────────────────

class CreateBookingApi {
  const CreateBookingApi(this._dio);
  final Dio _dio;

  /// Returns the created booking id on 201.
  Future<String> submit(CreateBookingRequest req) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.bookings,
      data: req.toJson(),
    );
    final data = response.data;
    return data?['id'] as String? ??
        data?['bookingId'] as String? ??
        data?['data']?['id'] as String? ??
        '';
  }
}

final _createBookingApiProvider = Provider<CreateBookingApi>(
  (ref) => CreateBookingApi(ref.watch(dioClientProvider)),
);

// ── State ─────────────────────────────────────────────────────────────────────

class CreateBookingState {
  const CreateBookingState({
    this.isLoading = false,
    this.bookingId,
    this.errorMessage,
  });

  final bool isLoading;
  final String? bookingId;
  final String? errorMessage;

  bool get isSuccess => bookingId != null && bookingId!.isNotEmpty;

  CreateBookingState copyWith({
    bool? isLoading,
    String? bookingId,
    String? errorMessage,
    bool clearError = false,
  }) => CreateBookingState(
    isLoading: isLoading ?? this.isLoading,
    bookingId: bookingId ?? this.bookingId,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class CreateBookingNotifier extends Notifier<CreateBookingState> {
  @override
  CreateBookingState build() => const CreateBookingState();

  void reset() => state = const CreateBookingState();

  /// Resolves all needed data from [formState] + [logisticsState] + [recipient]
  /// + [senderAddress] (used as lat/lng fallback for pickup) and posts the
  /// booking. Returns true on success.
  Future<bool> submit({
    required BookingFormState formState,
    required LogisticsOptionsState logisticsState,
    required Recipient recipient,
    required UserAddress? senderAddress,
  }) async {
    state = const CreateBookingState(isLoading: true);

    try {
      final trip = formState.detail?.trip;
      if (trip == null) {
        state = const CreateBookingState(errorMessage: 'No trip selected.');
        return false;
      }

      // Resolve selected option objects by label (unique key used in UI)
      final selectedPickup = logisticsState.pickupOptions
          .where((o) => o.label == formState.selectedPickupOption)
          .firstOrNull;

      final selectedDelivery = logisticsState.deliveryOptions
          .where((o) => o.label == formState.selectedDeliveryOption)
          .firstOrNull;

      if (selectedPickup == null) {
        state = const CreateBookingState(
          errorMessage: 'Please select a pickup option.',
        );
        return false;
      }

      // For default drop-off options the API returns no lat/lng.
      // Fall back to the sender's saved address coordinates for pickup,
      // and skip delivery coords (server will derive from recipient address).
      final pickupLat = selectedPickup.lat ?? senderAddress?.lat;
      final pickupLng = selectedPickup.lng ?? senderAddress?.lng;

      // deliveryLat/Lng are required by the DTO — taken from the selected delivery option.
      final deliveryLat = selectedDelivery?.lat;
      final deliveryLng = selectedDelivery?.lng;

      dev.log(
        '[CreateBooking] selectedPickupOption: ${formState.selectedPickupOption}\n'
        '  option.lat=${selectedPickup.lat}  option.lng=${selectedPickup.lng}\n'
        '  senderAddress.lat=${senderAddress?.lat}  senderAddress.lng=${senderAddress?.lng}\n'
        '  resolved pickupLat=$pickupLat  pickupLng=$pickupLng\n'
        '[CreateBooking] selectedDeliveryOption: ${formState.selectedDeliveryOption}\n'
        '  option.lat=${selectedDelivery?.lat}  option.lng=${selectedDelivery?.lng}\n'
        '  resolved deliveryLat=$deliveryLat  deliveryLng=$deliveryLng',
        name: 'Booking',
      );

      if (pickupLat == null || pickupLng == null) {
        state = const CreateBookingState(
          errorMessage:
              'Pickup coordinates are unavailable. Please add lat/lng to your sender address.',
        );
        return false;
      }

      if (deliveryLat == null || deliveryLng == null) {
        state = const CreateBookingState(
          errorMessage:
              'Delivery coordinates are unavailable. Please select a valid delivery option.',
        );
        return false;
      }

      final insurancePlan = formState.selectedInsurancePlan;

      final req = CreateBookingRequest(
        // Required
        tripId: trip.id,
        parcels: formState.parcels,
        pickupOption: selectedPickup.option,
        recipientId: recipient.id,
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        deliveryLat: deliveryLat,
        deliveryLng: deliveryLng,
        deliveryOption:
            (selectedDelivery != null && selectedDelivery.option.isNotEmpty)
            ? selectedDelivery.option
            : null,
        pickupDistanceKm: selectedPickup.distanceKm,
        deliveryDistanceKm: selectedDelivery?.distanceKm,
        insurancePlanId: insurancePlan?.id,
        insurancePremium: insurancePlan?.calculatePremium(formState.subtotal),
        couponCode: formState.promoCode.isNotEmpty ? formState.promoCode : null,
        pickupAddressId: formState.selectedSenderAddressId,
        deliveryAddressId: selectedDelivery?.addressId,
        recipientSnapshot: recipient,
      );

      // ── Debug: print full request body before sending ──────────────────────
      dev.log('[CreateBooking] POST ${ApiEndpoints.bookings}', name: 'Booking');
      dev.log('[CreateBooking] body: ${req.toJson()}', name: 'Booking');

      final api = ref.read(_createBookingApiProvider);
      final bookingId = await api.submit(req);

      dev.log(
        '[CreateBooking] success — bookingId: $bookingId',
        name: 'Booking',
      );

      state = CreateBookingState(bookingId: bookingId);
      return true;
    } on DioException catch (e) {
      dev.log(
        '[CreateBooking] DioException: ${e.response?.statusCode} ${e.response?.data}',
        name: 'Booking',
      );
      final msg = e.response?.data is Map
          ? (e.response!.data['message'] as String? ??
                'Failed to create booking.')
          : (e.message ?? 'Failed to create booking.');
      state = CreateBookingState(errorMessage: msg);
      return false;
    } catch (e) {
      dev.log('[CreateBooking] error: $e', name: 'Booking');
      state = CreateBookingState(errorMessage: e.toString());
      return false;
    }
  }
}

final createBookingProvider =
    NotifierProvider<CreateBookingNotifier, CreateBookingState>(
      CreateBookingNotifier.new,
    );
