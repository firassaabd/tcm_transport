import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/network/dio_client.dart';

// ── Payment option ─────────────────────────────────────────────────────────────

enum PaymentOption { minimum, total }

// ── Checkout response ──────────────────────────────────────────────────────────

class PaymentCheckout {
  const PaymentCheckout({
    required this.checkoutUrl,
    required this.checkoutSessionId,
    required this.paymentId,
  });

  final String checkoutUrl;
  final String checkoutSessionId;
  final String paymentId;

  factory PaymentCheckout.fromJson(Map<String, dynamic> json) =>
      PaymentCheckout(
        checkoutUrl: json['checkoutUrl'] as String,
        checkoutSessionId: (json['checkoutSessionId'] as String?) ?? '',
        paymentId: (json['paymentId'] as String?) ?? '',
      );
}

// ── Payment summary response ───────────────────────────────────────────────────

class PaymentSummary {
  const PaymentSummary({
    required this.bookingId,
    required this.currency,
    required this.totalPrice,
    required this.minimumDue,
    required this.netPaid,
    required this.bookingRemainingAmount,
    required this.minimumRemaining,
    required this.remainingCollectible,
    required this.canPayMinimum,
    required this.canPayTotal,
    required this.paymentStatus,
  });

  final String bookingId;
  final String currency;
  final double totalPrice;
  final double minimumDue;

  /// Total amount already paid (sum of confirmed payments).
  final double netPaid;

  final double bookingRemainingAmount;
  final double minimumRemaining;
  final double remainingCollectible;
  final bool canPayMinimum;
  final bool canPayTotal;

  /// One of: "UNPAID", "PARTIALLY_PAID", "PAID_IN_FULL"
  final String paymentStatus;

  bool get isUnpaid => paymentStatus == 'UNPAID';
  bool get isPartiallyPaid => paymentStatus == 'PARTIALLY_PAID';
  bool get isPaidInFull => paymentStatus == 'PAID_IN_FULL';

  static double _toDouble(dynamic v) =>
      v == null ? 0.0 : double.tryParse(v.toString()) ?? 0.0;

  factory PaymentSummary.fromJson(Map<String, dynamic> json) => PaymentSummary(
    bookingId: (json['bookingId'] as String?) ?? '',
    currency: (json['currency'] as String?) ?? 'EUR',
    totalPrice: _toDouble(json['totalPrice']),
    minimumDue: _toDouble(json['minimumDue']),
    netPaid: _toDouble(json['netPaid']),
    bookingRemainingAmount: _toDouble(json['bookingRemainingAmount']),
    minimumRemaining: _toDouble(json['minimumRemaining']),
    remainingCollectible: _toDouble(json['remainingCollectible']),
    canPayMinimum: (json['canPayMinimum'] as bool?) ?? true,
    canPayTotal: (json['canPayTotal'] as bool?) ?? true,
    paymentStatus: (json['paymentStatus'] as String?) ?? 'UNPAID',
  );
}

// ── API ────────────────────────────────────────────────────────────────────────

class PaymentApi {
  const PaymentApi(this._dio);
  final Dio _dio;

  Future<PaymentCheckout> getCheckout({
    required String bookingId,
    required PaymentOption option,
  }) async {
    final optionParam = option == PaymentOption.minimum ? 'MINIMUM' : 'TOTAL';
    final response = await _dio.post<Map<String, dynamic>>(
      '/payments/checkout/$bookingId',
      queryParameters: {'option': optionParam},
    );
    return PaymentCheckout.fromJson(response.data!);
  }

  Future<PaymentSummary> getSummary(String bookingId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/payments/bookings/$bookingId/summary',
    );
    return PaymentSummary.fromJson(response.data!);
  }
}

final _paymentApiProvider = Provider<PaymentApi>(
  (ref) => PaymentApi(ref.watch(dioClientProvider)),
);

// ── Checkout state + notifier ──────────────────────────────────────────────────

class PaymentState {
  const PaymentState({
    this.isLoading = false,
    this.checkout,
    this.errorMessage,
  });

  final bool isLoading;
  final PaymentCheckout? checkout;
  final String? errorMessage;
}

class PaymentNotifier extends Notifier<PaymentState> {
  @override
  PaymentState build() => const PaymentState();

  void reset() => state = const PaymentState();

  Future<PaymentCheckout?> fetchCheckout({
    required String bookingId,
    required PaymentOption option,
  }) async {
    state = const PaymentState(isLoading: true);
    try {
      final checkout = await ref
          .read(_paymentApiProvider)
          .getCheckout(bookingId: bookingId, option: option);
      state = PaymentState(checkout: checkout);
      return checkout;
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['message'] as String? ?? 'Payment failed.')
          : (e.message ?? 'Payment failed.');
      state = PaymentState(errorMessage: msg);
      return null;
    } catch (e) {
      state = PaymentState(errorMessage: e.toString());
      return null;
    }
  }
}

final paymentProvider = NotifierProvider<PaymentNotifier, PaymentState>(
  PaymentNotifier.new,
);

// ── Summary state + notifier ───────────────────────────────────────────────────

class PaymentSummaryState {
  const PaymentSummaryState({
    this.isLoading = false,
    this.summary,
    this.errorMessage,
  });

  final bool isLoading;
  final PaymentSummary? summary;
  final String? errorMessage;
}

class PaymentSummaryNotifier extends Notifier<PaymentSummaryState> {
  @override
  PaymentSummaryState build() => const PaymentSummaryState();

  void reset() => state = const PaymentSummaryState();

  /// Fetches the payment summary for [bookingId].
  /// Returns the summary on success, null on failure.
  Future<PaymentSummary?> fetch(String bookingId) async {
    state = const PaymentSummaryState(isLoading: true);
    try {
      final summary =
          await ref.read(_paymentApiProvider).getSummary(bookingId);
      state = PaymentSummaryState(summary: summary);
      return summary;
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['message'] as String? ??
              'Failed to load payment summary.')
          : (e.message ?? 'Failed to load payment summary.');
      state = PaymentSummaryState(errorMessage: msg);
      return null;
    } catch (e) {
      state = PaymentSummaryState(errorMessage: e.toString());
      return null;
    }
  }
}

final paymentSummaryProvider =
    NotifierProvider<PaymentSummaryNotifier, PaymentSummaryState>(
      PaymentSummaryNotifier.new,
    );
