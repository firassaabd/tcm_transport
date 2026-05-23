// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BookingController)
const bookingControllerProvider = BookingControllerProvider._();

final class BookingControllerProvider
    extends $NotifierProvider<BookingController, BookingFormState> {
  const BookingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookingControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookingControllerHash();

  @$internal
  @override
  BookingController create() => BookingController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookingFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookingFormState>(value),
    );
  }
}

String _$bookingControllerHash() => r'f4a2c60ab5d7a3ba83a03bce275beeb8b90ae099';

abstract class _$BookingController extends $Notifier<BookingFormState> {
  BookingFormState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<BookingFormState, BookingFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BookingFormState, BookingFormState>,
              BookingFormState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
