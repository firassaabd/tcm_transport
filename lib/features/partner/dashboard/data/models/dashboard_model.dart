/// Mock data models for the delivery partner dashboard.
/// Phase 2 will replace with Freezed + API.

class DeliveryPartnerProfile {
  const DeliveryPartnerProfile({
    required this.name,
    required this.isApproved,
    required this.isOnline,
    this.avatarUrl,
  });

  final String name;
  final bool isApproved;
  final bool isOnline;
  final String? avatarUrl;
}

class ActiveTripSummary {
  const ActiveTripSummary({
    required this.origin,
    required this.destination,
    required this.departsInDays,
    required this.capacityUsedKg,
    required this.capacityTotalKg,
    required this.shipmentCount,
  });

  final String origin;
  final String destination;
  final int departsInDays;
  final double capacityUsedKg;
  final double capacityTotalKg;
  final int shipmentCount;

  double get capacityProgress =>
      capacityTotalKg == 0 ? 0 : capacityUsedKg / capacityTotalKg;
}

class ActionItem {
  const ActionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
  });

  final String id;
  final String title;
  final String subtitle;
  final dynamic iconData; // IconData
  final dynamic iconColor;
  final dynamic iconBg;
}

class EarningsSummary {
  const EarningsSummary({
    required this.availableBalance,
    required this.thisMonthEarnings,
    this.currency = 'EUR',
  });

  final double availableBalance;
  final double thisMonthEarnings;
  final String currency;

  String get symbol => switch (currency) {
    'EUR' => '€',
    'USD' => '\$',
    'GBP' => '£',
    _ => currency,
  };

  String _fmt(double v) {
    final s = v.toStringAsFixed(2);
    // Insert thousands separator
    final parts = s.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
      buf.write(intPart[i]);
    }
    return '$symbol${buf.toString()}.${parts[1]}';
  }

  String get formattedBalance => _fmt(availableBalance);
  String get formattedMonthly => _fmt(thisMonthEarnings);
}

// ── Mock snapshot — matches Figma exactly ────────────────────────────────────

const kMockPartner = DeliveryPartnerProfile(
  name: 'Ahmed Hassan',
  isApproved: true,
  isOnline: true,
);

const kMockActiveTrip = ActiveTripSummary(
  origin: 'Paris',
  destination: 'Tunis',
  departsInDays: 2,
  capacityUsedKg: 35,
  capacityTotalKg: 50,
  shipmentCount: 8,
);

const kMockEarnings = EarningsSummary(
  availableBalance: 1245.50,
  thisMonthEarnings: 3890.00,
);
