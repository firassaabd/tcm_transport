const List<String> kHubApiDays = [
  'MONDAY',
  'TUESDAY',
  'WEDNESDAY',
  'THURSDAY',
  'FRIDAY',
  'SATURDAY',
  'SUNDAY',
];

class OpeningHoursRequest {
  const OpeningHoursRequest({
    required this.day,
    required this.isOpen,
    this.openTime,
    this.closeTime,
  });

  final String day; // MONDAY … SUNDAY
  final bool isOpen;
  final String? openTime; // HH:mm
  final String? closeTime; // HH:mm

  Map<String, dynamic> toJson() => {
    'day': day,
    'isOpen': isOpen,
    'openTime': openTime ?? '00:00',
    'closeTime': closeTime ?? '00:00',
  };
}

class CreateHubRequest {
  const CreateHubRequest({
    required this.name,
    required this.country,
    required this.city,
    required this.address,
    required this.maxParcelWeightKg,
    required this.maxParcelVolumeM3,
    required this.managerId,
    required this.openingHours,
    this.type = 'FIRST_LAST_MILE',
  });

  final String name;
  final String country;
  final String city;
  final String address;
  final String type;
  final int maxParcelWeightKg;
  final double maxParcelVolumeM3;
  final String managerId;
  final List<OpeningHoursRequest> openingHours;

  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'city': city,
    'address': address,
    'type': type,
    'maxParcelWeightKg': maxParcelWeightKg,
    'maxParcelVolumeM3': maxParcelVolumeM3,
    'managerId': managerId,
    'openingHours': openingHours.map((h) => h.toJson()).toList(),
  };
}
