// ─────────────────────────────────────────────────────────────────────────────
// Recipient snapshot — from booking.recipientSnapshot
// ─────────────────────────────────────────────────────────────────────────────

class HubRecipientSnapshot {
  const HubRecipientSnapshot({
    required this.firstName,
    required this.lastName,
  });

  final String firstName;
  final String lastName;

  String get fullName => '$firstName $lastName'.trim();

  factory HubRecipientSnapshot.fromJson(Map<String, dynamic> json) =>
      HubRecipientSnapshot(
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Parcel item — one inventory card.
// Flattened from: bucket.data[batch].bookings[booking].parcels[parcel]
// Carries parent booking context for display.
// ─────────────────────────────────────────────────────────────────────────────

class HubParcelItem {
  const HubParcelItem({
    required this.id,
    required this.bookingId,
    required this.bucket,
    this.recipient,
    this.clientName,
    this.bookingStatus,
    this.isOriginHub,
  });

  /// Parcel's own UUID.
  final String id;
  final String bookingId;
  final String bucket; // 'STORED' | 'READY' | 'RELEASED'
  final HubRecipientSnapshot? recipient;

  /// Full name from booking.client (e.g. "Aymen Chabbi").
  final String? clientName;
  final String? bookingStatus;

  /// true → hub is origin, false → hub is destination, null → unknown.
  final bool? isOriginHub;

  // ── UI helpers ─────────────────────────────────────────────────────────────

  String get shortRef =>
      '#${id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase()}';

  String get bookingRef =>
      '#${bookingId.length >= 8 ? bookingId.substring(0, 8).toUpperCase() : bookingId.toUpperCase()}';

  String get recipientName =>
      recipient?.fullName.isNotEmpty == true ? recipient!.fullName : '—';

  String get senderLabel {
    if (isOriginHub == true) return 'Origin';
    if (isOriginHub == false) return 'Destination';
    return 'Hub';
  }

  String get displayStatus => switch (bucket) {
        'STORED' => 'Stored',
        'READY' => 'Ready',
        'RELEASED' => 'Released',
        _ => bucket,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Booking — one entry inside batch.bookings[]
// ─────────────────────────────────────────────────────────────────────────────

class HubBatchBooking {
  const HubBatchBooking({
    required this.id,
    required this.parcels,
    this.recipient,
    this.status,
    this.originHubId,
    this.destinationHubId,
  });

  final String id;
  final List<HubParcelItem> parcels;
  final HubRecipientSnapshot? recipient;
  final String? status;
  final String? originHubId;
  final String? destinationHubId;

  factory HubBatchBooking.fromJson(
    Map<String, dynamic> json, {
    required String bucket,
    required String? hubId,
  }) {
    final bookingId = json['id'] as String? ?? '';
    final recipientJson = json['recipientSnapshot'] as Map<String, dynamic>?;
    final recipient =
        recipientJson != null ? HubRecipientSnapshot.fromJson(recipientJson) : null;
    final clientJson = json['client'] as Map<String, dynamic>?;
    final clientFirstName = clientJson?['firstName'] as String? ?? '';
    final clientLastName = clientJson?['lastName'] as String? ?? '';
    final clientName = '$clientFirstName $clientLastName'.trim();
    final originHubId = json['originHubId'] as String?;
    final destinationHubId = json['destinationHubId'] as String?;
    final bool? isOriginHub = hubId == null
        ? null
        : originHubId == hubId
            ? true
            : destinationHubId == hubId
                ? false
                : null;
    final status = json['status'] as String?;

    final parcelsJson = json['parcels'] as List<dynamic>? ?? [];
    final parcels = parcelsJson.map((p) {
      final pMap = p as Map<String, dynamic>;
      return HubParcelItem(
        id: pMap['id'] as String? ?? '',
        bookingId: bookingId,
        bucket: bucket,
        recipient: recipient,
        clientName: clientName.isNotEmpty ? clientName : null,
        bookingStatus: status,
        isOriginHub: isOriginHub,
      );
    }).toList();

    return HubBatchBooking(
      id: bookingId,
      parcels: parcels,
      recipient: recipient,
      status: status,
      originHubId: originHubId,
      destinationHubId: destinationHubId,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Batch — one entry in bucket.data[]
// ─────────────────────────────────────────────────────────────────────────────

class HubBatchItem {
  const HubBatchItem({
    required this.id,
    required this.status,
    required this.bookings,
  });

  final String id;

  /// e.g. CREATED_BY_SCHEDULER | ACCEPTED_BY_TRANSPORTEUR | …
  final String status;
  final List<HubBatchBooking> bookings;

  /// All parcels from all bookings in this batch.
  List<HubParcelItem> get flatParcels =>
      bookings.expand((b) => b.parcels).toList();

  factory HubBatchItem.fromJson(
    Map<String, dynamic> json, {
    required String bucket,
    required String? hubId,
  }) {
    final bookingsJson = json['bookings'] as List<dynamic>? ?? [];
    return HubBatchItem(
      id: json['id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      bookings: bookingsJson
          .map((b) => HubBatchBooking.fromJson(
                b as Map<String, dynamic>,
                bucket: bucket,
                hubId: hubId,
              ))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bucket — STORED / READY / RELEASED
// ─────────────────────────────────────────────────────────────────────────────

class HubBucketData {
  const HubBucketData({
    required this.countBatches,
    required this.countBookings,
    required this.countParcels,
    required this.items,
  });

  final int countBatches;
  final int countBookings;

  /// Total parcel count for this bucket (from API, covers all pages).
  final int countParcels;

  /// Batch items returned on the current page.
  final List<HubBatchItem> items;

  /// All parcels flattened from batch → booking → parcel.
  List<HubParcelItem> get flatParcels =>
      items.expand((batch) => batch.flatParcels).toList();

  static const empty = HubBucketData(
    countBatches: 0,
    countBookings: 0,
    countParcels: 0,
    items: [],
  );

  factory HubBucketData.fromJson(
    Map<String, dynamic> json, {
    required String bucket,
    required String? hubId,
  }) {
    return HubBucketData(
      countBatches: (json['countBatches'] as num?)?.toInt() ?? 0,
      countBookings: (json['countBookings'] as num?)?.toInt() ?? 0,
      countParcels: (json['countParcels'] as num?)?.toInt() ?? 0,
      items: (json['data'] as List<dynamic>? ?? [])
          .map((e) => HubBatchItem.fromJson(
                e as Map<String, dynamic>,
                bucket: bucket,
                hubId: hubId,
              ))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full batches response
// ─────────────────────────────────────────────────────────────────────────────

class HubBatchesResponse {
  const HubBatchesResponse({
    required this.hubId,
    required this.countBatches,
    required this.countBookings,
    required this.countParcels,
    required this.totalWeightKg,
    required this.totalVolumeM3,
    required this.stored,
    required this.ready,
    required this.released,
  });

  final String hubId;
  final int countBatches;
  final int countBookings;

  /// Total parcels across ALL buckets.
  final int countParcels;

  final double totalWeightKg;
  final double totalVolumeM3;

  final HubBucketData stored;
  final HubBucketData ready;
  final HubBucketData released;

  /// All parcels flattened from this response's buckets.
  List<HubParcelItem> get allParcels =>
      [...stored.flatParcels, ...ready.flatParcels, ...released.flatParcels];

  factory HubBatchesResponse.fromJson(Map<String, dynamic> json) {
    // Handle optional {"data": {...}} envelope from some API wrappers.
    final body = json['buckets'] is Map
        ? json
        : (json['data'] is Map ? json['data'] as Map<String, dynamic> : json);
    final hubId = body['hubId'] as String? ?? '';
    final buckets = body['buckets'] as Map<String, dynamic>? ?? {};

    return HubBatchesResponse(
      hubId: hubId,
      countBatches: (body['countBatches'] as num?)?.toInt() ?? 0,
      countBookings: (body['countBookings'] as num?)?.toInt() ?? 0,
      countParcels: (body['countParcels'] as num?)?.toInt() ?? 0,
      totalWeightKg: (body['totalWeightKg'] as num?)?.toDouble() ?? 0,
      totalVolumeM3: (body['totalVolumeM3'] as num?)?.toDouble() ?? 0,
      stored: buckets['STORED'] is Map
          ? HubBucketData.fromJson(
              buckets['STORED'] as Map<String, dynamic>,
              bucket: 'STORED',
              hubId: hubId,
            )
          : HubBucketData.empty,
      ready: buckets['READY'] is Map
          ? HubBucketData.fromJson(
              buckets['READY'] as Map<String, dynamic>,
              bucket: 'READY',
              hubId: hubId,
            )
          : HubBucketData.empty,
      released: buckets['RELEASED'] is Map
          ? HubBucketData.fromJson(
              buckets['RELEASED'] as Map<String, dynamic>,
              bucket: 'RELEASED',
              hubId: hubId,
            )
          : HubBucketData.empty,
    );
  }
}
