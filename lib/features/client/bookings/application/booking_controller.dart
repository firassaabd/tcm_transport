import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_model.dart';
import 'package:tcm_transport/features/client/bookings/data/models/logistics_options_model.dart';
import 'package:tcm_transport/features/client/home/data/models/trip_model.dart';

part 'booking_controller.g.dart';

@Riverpod(keepAlive: true)
class BookingController extends _$BookingController {
  @override
  BookingFormState build() => BookingFormState();

  // ── Flow init / reset ──────────────────────────────

  void initTrip(TripModel trip) {
    final detail = mockDetailForTrip(trip);
    state = BookingFormState(
      detail: detail,
      pickupStop: detail.pickupStops.first,
      deliveryStop: detail.deliveryStops.first,
      parcels: [const ParcelEntry(id: 'p1', weightKg: 1)],
    );
  }

  void reset() => state = BookingFormState();

  // ── Stop selection ─────────────────────────────────

  void setPickupStop(String city) => state = state.copyWith(pickupStop: city);
  void setDeliveryStop(String city) =>
      state = state.copyWith(deliveryStop: city);

  // ── Receiver ───────────────────────────────────────

  void selectReceiver(String? id) =>
      state = state.copyWith(selectedReceiverId: id);

  void toggleReceiverSection() =>
      state = state.copyWith(isReceiverExpanded: !state.isReceiverExpanded);

  // ── Sender address ─────────────────────────────────

  void selectSenderAddress(String? id) =>
      state = state.copyWith(selectedSenderAddressId: id);

  // ── Parcels ────────────────────────────────────────

  /// Maximum total weight allowed = last pricing rule's maxKg, or 200 fallback.
  double get _maxTotalKg {
    final rules = state.detail?.trip.pricingRules ?? [];
    if (rules.isEmpty) return 200.0;
    return rules.last.maxKg;
  }

  void addParcel() {
    // Block if total weight is already at the max allowed
    if (state.totalWeightKg >= _maxTotalKg) return;
    final id =
        'p${state.parcels.length + 1}_${DateTime.now().millisecondsSinceEpoch}';
    state = state.copyWith(
      parcels: [...state.parcels, ParcelEntry(id: id, weightKg: 1)],
      parcelsConfirmed: false,
      clearPickupOption: true,
      clearDeliveryOption: true,
    );
  }

  void removeParcel(String id) {
    if (state.parcels.length <= 1) return;
    state = state.copyWith(
      parcels: state.parcels.where((p) => p.id != id).toList(),
      parcelsConfirmed: false,
      clearPickupOption: true,
      clearDeliveryOption: true,
    );
  }

  void _updateParcel(String id, ParcelEntry Function(ParcelEntry) fn) {
    state = state.copyWith(
      parcels: state.parcels.map((p) => p.id == id ? fn(p) : p).toList(),
      parcelsConfirmed: false,
      clearPickupOption: true,
      clearDeliveryOption: true,
    );
  }

  void updateParcelWeight(String id, double weight) {
    final maxTotal = _maxTotalKg;
    // Minimum 1kg per parcel
    final clamped = weight.clamp(1.0, maxTotal);
    // The other parcels' total weight
    final othersTotal = state.parcels
        .where((p) => p.id != id)
        .fold(0.0, (s, p) => s + p.weightKg);
    // Don't let this parcel push the total over maxTotal
    final allowed = (maxTotal - othersTotal).clamp(1.0, maxTotal);
    final finalWeight = clamped.clamp(1.0, allowed);
    _updateParcel(id, (p) => p.copyWith(weightKg: finalWeight));
  }

  void incrementWeight(String id) {
    final p = state.parcels.firstWhere((p) => p.id == id);
    updateParcelWeight(id, p.weightKg + 1);
  }

  void decrementWeight(String id) {
    final p = state.parcels.firstWhere((p) => p.id == id);
    updateParcelWeight(id, p.weightKg - 1);
  }

  void updateParcelDimensions(String id, {double? l, double? w, double? h}) {
    _updateParcel(id, (p) => p.copyWith(lengthCm: l, widthCm: w, heightCm: h));
  }

  void updateParcelEstimatedValue(String id, double? value) => _updateParcel(
    id,
    (p) => p.copyWith(
      estimatedValue: value,
      clearEstimatedValue: value == null,
    ),
  );

  void updateParcelDescription(String id, String desc) =>
      _updateParcel(id, (p) => p.copyWith(description: desc));

  void updateParcelTag1(String id, String tag) =>
      _updateParcel(id, (p) => p.copyWith(tag1: tag));

  void updateParcelTag2(String id, String tag) =>
      _updateParcel(id, (p) => p.copyWith(tag2: tag));

  /// Confirm parcels — triggers logistics-options API in the UI layer.
  void confirmParcels() => state = state.copyWith(parcelsConfirmed: true);

  /// Edit parcels — hides options, resets selections, requires re-confirm.
  void editParcels() => state = state.copyWith(
    parcelsConfirmed: false,
    clearPickupOption: true,
    clearDeliveryOption: true,
  );

  // ── Dynamic options (from API) ─────────────────────

  void selectPickupOption(String option, {double price = 0}) =>
      state = state.copyWith(
        selectedPickupOption: option,
        selectedPickupFee: price,
      );

  void selectDeliveryOption(String option, {double price = 0}) =>
      state = state.copyWith(
        selectedDeliveryOption: option,
        selectedDeliveryFee: price,
      );

  // ── Insurance ──────────────────────────────────────

  void setInsurance(InsurancePlan? plan) => state = state.copyWith(
    selectedInsurancePlan: plan,
    clearInsurance: plan == null,
  );

  // ── Promo ──────────────────────────────────────────

  void setPromoCode(String code) => state = state.copyWith(promoCode: code);
}
