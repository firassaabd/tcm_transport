class UpdateOpeningHourRequest {
  const UpdateOpeningHourRequest({
    required this.day,
    required this.isOpen,
    this.openTime,
    this.closeTime,
  });

  final String day;
  final bool isOpen;
  final String? openTime;
  final String? closeTime;

  Map<String, dynamic> toJson() => {
        'day': day,
        'isOpen': isOpen,
        if (openTime != null) 'openTime': openTime,
        if (closeTime != null) 'closeTime': closeTime,
      };
}

class UpdateHubRequest {
  const UpdateHubRequest({
    this.name,
    this.country,
    this.city,
    this.address,
    this.maxParcelWeightKg,
    this.maxParcelVolumeM3,
    this.openingHours,
  });

  final String? name;
  final String? country;
  final String? city;
  final String? address;
  final int? maxParcelWeightKg;
  final double? maxParcelVolumeM3;
  final List<UpdateOpeningHourRequest>? openingHours;

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (country != null) 'country': country,
        if (city != null) 'city': city,
        if (address != null) 'address': address,
        if (maxParcelWeightKg != null) 'maxParcelWeightKg': maxParcelWeightKg,
        if (maxParcelVolumeM3 != null) 'maxParcelVolumeM3': maxParcelVolumeM3,
        if (openingHours != null)
          'openingHours': openingHours!.map((e) => e.toJson()).toList(),
      };
}
