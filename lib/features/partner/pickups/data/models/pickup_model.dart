// ─────────────────────────────────────────────────────────────────────────────
// API models — returned by POST /transporteur/pickups/scan
//              then GET  /transporteur/pickups/{pickupId}
// ─────────────────────────────────────────────────────────────────────────────

class PickupApiParcel {
  const PickupApiParcel({
    required this.id,
    required this.weightKg,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.estimatedValue,
    this.customsItems,
  });

  final String id;
  final double weightKg;
  final double? lengthCm;
  final double? widthCm;
  final double? heightCm;
  final double? estimatedValue;

  /// Raw customsItems array from the API, if present.
  final List<Map<String, dynamic>>? customsItems;

  /// Quantity from the first customsItem, or 1 when not present.
  int get quantity {
    if (customsItems != null && customsItems!.isNotEmpty) {
      final q = customsItems!.first['quantity'];
      if (q is int) return q;
      return (q as num?)?.toInt() ?? 1;
    }
    return 1;
  }

  factory PickupApiParcel.fromJson(Map<String, dynamic> json) => PickupApiParcel(
    id: json['id'] as String? ?? '',
    weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
    lengthCm: (json['lengthCm'] as num?)?.toDouble(),
    widthCm: (json['widthCm'] as num?)?.toDouble(),
    heightCm: (json['heightCm'] as num?)?.toDouble(),
    estimatedValue: double.tryParse(json['estimatedValue']?.toString() ?? ''),
    customsItems:
        (json['customsItems'] as List?)?.cast<Map<String, dynamic>>(),
  );
}

class PickupApiBooking {
  const PickupApiBooking({
    required this.id,
    required this.recipientSnapshot,
    required this.trip,
    required this.parcels,
    required this.client,
    this.totalWeightKg,
    this.remainingAmount = 0,
  });

  final String id;
  final double? totalWeightKg;
  final double remainingAmount;
  final Map<String, dynamic> recipientSnapshot;
  final Map<String, dynamic> trip;
  final List<PickupApiParcel> parcels;
  final Map<String, dynamic> client;

  String get senderName {
    final fn = client['firstName'] as String? ?? '';
    final ln = client['lastName'] as String? ?? '';
    return '$fn $ln'.trim().ifEmpty('—');
  }

  String get receiverName {
    // API may return a combined `name` field or separate first/last
    final full = recipientSnapshot['name'] as String?;
    if (full != null && full.isNotEmpty) return full;
    final fn = recipientSnapshot['firstName'] as String? ?? '';
    final ln = recipientSnapshot['lastName'] as String? ?? '';
    return '$fn $ln'.trim().ifEmpty('—');
  }

  String get departureCity => trip['departureCity'] as String? ?? '';
  String get arrivalCity => trip['arrivalCity'] as String? ?? '';
  String get route => '$departureCity → $arrivalCity';

  factory PickupApiBooking.fromJson(Map<String, dynamic> json) {
    final parcelsList =
        (json['parcels'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return PickupApiBooking(
      id: json['id'] as String? ?? '',
      totalWeightKg: (json['totalWeightKg'] as num?)?.toDouble(),
      remainingAmount: double.tryParse(
              json['remainingAmount']?.toString() ?? '') ??
          (json['remainingAmount'] as num?)?.toDouble() ??
          0,
      recipientSnapshot:
          (json['recipientSnapshot'] as Map<String, dynamic>?) ?? {},
      trip: (json['trip'] as Map<String, dynamic>?) ?? {},
      parcels: parcelsList.map(PickupApiParcel.fromJson).toList(),
      client: (json['client'] as Map<String, dynamic>?) ?? {},
    );
  }
}

/// Single artifact attached to a pickup (photo uploaded during verification).
class PickupArtifact {
  const PickupArtifact({required this.type, required this.fileUrl});

  /// e.g. "PARCEL" or "IDENTITY"
  final String type;
  final String fileUrl;

  factory PickupArtifact.fromJson(Map<String, dynamic> json) => PickupArtifact(
    type: json['type'] as String? ?? '',
    fileUrl: json['fileUrl'] as String? ?? '',
  );
}

/// Full pickup object returned by GET /transporteur/pickups/{id}
class PickupApiResponse {
  const PickupApiResponse({
    required this.id,
    required this.bookingId,
    required this.status,
    required this.booking,
    this.artifacts = const [],
  });

  final String id;
  final String bookingId;
  final String status;
  final PickupApiBooking booking;

  /// Artifacts already uploaded for this pickup (may be empty).
  final List<PickupArtifact> artifacts;

  /// First segment of the UUID — used as the short booking reference.
  String get shortRef => bookingId.split('-').first.toUpperCase();

  factory PickupApiResponse.fromJson(Map<String, dynamic> json) {
    final bookingJson = json['booking'] as Map<String, dynamic>?;
    final rawArtifacts =
        (json['artifacts'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return PickupApiResponse(
      id: json['id'] as String? ?? '',
      bookingId: json['bookingId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      artifacts: rawArtifacts.map(PickupArtifact.fromJson).toList(),
      booking: bookingJson != null
          ? PickupApiBooking.fromJson(bookingJson)
          : const PickupApiBooking(
              id: '',
              recipientSnapshot: {},
              trip: {},
              parcels: [],
              client: {},
              remainingAmount: 0,
            ),
    );
  }
}

extension _StringX on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

// ─────────────────────────────────────────────────────────────────────────────
// Legacy UI model (kept for backward compatibility — see PickupApiResponse)
// ─────────────────────────────────────────────────────────────────────────────

/// Pickup verification status
enum PickupVerificationStatus { unverified, verified, rejected }

/// A single pending pickup shown after scanning QR
class PickupDetail {
  const PickupDetail({
    required this.bookingRef,
    required this.senderName,
    required this.receiverName,
    required this.parcelCount,
    required this.declaredWeightKg,
    required this.origin,
    required this.destination,
    this.status = PickupVerificationStatus.unverified,
  });

  final String bookingRef;
  final String senderName;
  final String receiverName;
  final int parcelCount;
  final double declaredWeightKg;
  final String origin;
  final String destination;
  final PickupVerificationStatus status;

  String get route => '$origin → $destination';
}

/// Mock — returned after "scanning" a QR code
const kMockPickup = PickupDetail(
  bookingRef: 'BK-2026-0247',
  senderName: 'Sophie Martin',
  receiverName: 'Karim Benali',
  parcelCount: 2,
  declaredWeightKg: 12.5,
  origin: 'Paris',
  destination: 'Tunis',
);

/// Photo upload slot — each slot has optional guidance shown in an info popup.
/// [artifactType] maps to the `type` field sent to POST /transporteur/pickups/{id}/artifacts.
class PhotoSlot {
  PhotoSlot({
    required this.id,
    required this.label,
    required this.hint,
    required this.icon,
    required this.artifactType,
    this.guidance,
    this.pickedPath,
    this.isUploading = false,
    this.isUploadSuccess = false,
    this.isPreloaded = false,
    this.uploadError,
  });

  final String id;
  final String label;
  final String hint;
  final String icon;
  final String artifactType; // 'IDENTITY' or 'PARCEL'
  final String? guidance;

  String? pickedPath;
  bool isUploading;
  bool isUploadSuccess;

  /// True when this artifact was already present on the backend at page load.
  /// Pre-loaded slots show as completed but disable the upload/replace button.
  bool isPreloaded;

  String? uploadError;

  /// True only after a successful API upload — not just after picking.
  bool get isUploaded => isUploadSuccess;

  /// Only 2 required photos for v1 pickup verification.
  static List<PhotoSlot> build() => [
    PhotoSlot(
      id: 'sender_with_parcel',
      label: 'Sender with Parcel',
      hint: 'Required • Sender beside or holding their parcel(s)',
      icon: 'camera',
      artifactType: 'PARCEL',
      guidance:
          'Take a clear photo showing the sender standing next to or '
          'holding their parcel(s).\n\n'
          '✓  Both the sender\'s face and the parcel(s) must be visible\n'
          '✓  Good lighting — avoid dark or blurry photos\n'
          '✓  Include all parcels in the same shot if possible\n\n'
          'This photo confirms the physical handover has taken place.',
    ),
    PhotoSlot(
      id: 'receiver_id',
      label: 'Sender ID',
      hint: 'Required • National ID card or passport of the sender',
      icon: 'badge',
      artifactType: 'IDENTITY',
      guidance:
          'Take a clear photo of the receiver\'s identity document.\n\n'
          '✓  National ID card (front side) or passport photo page\n'
          '✓  All text must be readable — avoid glare or shadows\n'
          '✓  The full document must be visible, not cropped\n\n'
          'This is required to confirm delivery to the correct person.',
    ),
  ];
}
