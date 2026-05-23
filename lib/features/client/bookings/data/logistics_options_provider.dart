import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/constants/api_endpoints.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/core/network/error_interceptor.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_model.dart';
import 'package:tcm_transport/features/client/bookings/data/models/logistics_options_model.dart';

// ── Request ───────────────────────────────────────────────────────────────────

class LogisticsOptionsRequest {
  const LogisticsOptionsRequest({
    required this.clientId,
    required this.tripId,
    required this.senderAddressId,
    required this.recipientId,
    required this.parcels,
  });

  final String clientId;
  final String tripId;
  final String senderAddressId;
  final String recipientId;
  final List<ParcelEntry> parcels;

  Map<String, dynamic> toJson() {
    final parcelList = parcels
        .map(
          (p) => {
            'weightKg': p.weightKg,
            if (p.lengthCm != null) 'lengthCm': p.lengthCm,
            if (p.widthCm != null) 'widthCm': p.widthCm,
            if (p.heightCm != null) 'heightCm': p.heightCm,
          },
        )
        .toList();

    return {
      'clientId': clientId,
      'tripId': tripId,
      'senderAddressId': senderAddressId,
      'recipientId': recipientId,
      'parcels': parcelList,
    };
  }
}

// ── APIs ──────────────────────────────────────────────────────────────────────

class LogisticsOptionsApi {
  const LogisticsOptionsApi(this._dio);
  final Dio _dio;

  Future<LogisticsOptionsResult> fetchOptions(
    LogisticsOptionsRequest req,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/logistics-options',
      data: req.toJson(),
    );
    return LogisticsOptionsResult.fromJson(response.data!);
  }

  Future<List<InsurancePlan>> fetchInsurancePlans() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.insurancePlans);
    final data = response.data;
    final list = data is List
        ? data.cast<Map<String, dynamic>>()
        : (data is Map && data['data'] is List)
            ? (data['data'] as List).cast<Map<String, dynamic>>()
            : <Map<String, dynamic>>[];
    return list.map(InsurancePlan.fromJson).toList();
  }
}

final _logisticsApiProvider = Provider<LogisticsOptionsApi>(
  (ref) => LogisticsOptionsApi(ref.watch(dioClientProvider)),
);

// ── State ─────────────────────────────────────────────────────────────────────

class LogisticsOptionsState {
  const LogisticsOptionsState({
    this.pickupOptions = const [],
    this.deliveryOptions = const [],
    this.insurancePlans = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<PickupOption> pickupOptions;
  final List<DeliveryOption> deliveryOptions;
  final List<InsurancePlan> insurancePlans;
  final bool isLoading;
  final String? errorMessage;

  bool get hasLoaded =>
      pickupOptions.isNotEmpty ||
      deliveryOptions.isNotEmpty ||
      insurancePlans.isNotEmpty;

  LogisticsOptionsState copyWith({
    List<PickupOption>? pickupOptions,
    List<DeliveryOption>? deliveryOptions,
    List<InsurancePlan>? insurancePlans,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => LogisticsOptionsState(
    pickupOptions: pickupOptions ?? this.pickupOptions,
    deliveryOptions: deliveryOptions ?? this.deliveryOptions,
    insurancePlans: insurancePlans ?? this.insurancePlans,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class LogisticsOptionsNotifier extends Notifier<LogisticsOptionsState> {
  @override
  LogisticsOptionsState build() => const LogisticsOptionsState();

  void reset() => state = const LogisticsOptionsState();

  Future<void> fetch(LogisticsOptionsRequest req) async {
    state = const LogisticsOptionsState(isLoading: true);
    try {
      final api = ref.read(_logisticsApiProvider);

      // Fetch logistics options and insurance plans in parallel
      final results = await Future.wait([
        api.fetchOptions(req),
        api.fetchInsurancePlans(),
      ]);

      final logisticsResult = results[0] as LogisticsOptionsResult;
      final plans = results[1] as List<InsurancePlan>;

      state = LogisticsOptionsState(
        pickupOptions: logisticsResult.pickupOptions,
        deliveryOptions: logisticsResult.deliveryOptions,
        insurancePlans: plans,
      );
    } on DioException catch (e) {
      // Extract API error message (e.g. "No active platform pricing for SWEDEN.")
      String msg;
      if (e.response?.data is Map) {
        msg = e.response!.data['message'] as String? ??
            'Failed to load shipping options.';
      } else {
        msg = e.message ?? 'Failed to load shipping options.';
      }
      state = LogisticsOptionsState(errorMessage: msg);
    } catch (e) {
      final msg = e is ApiException ? e.message : e.toString();
      state = LogisticsOptionsState(errorMessage: msg);
    }
  }
}

final logisticsOptionsProvider =
    NotifierProvider<LogisticsOptionsNotifier, LogisticsOptionsState>(
      LogisticsOptionsNotifier.new,
    );
