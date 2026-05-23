/// Pure data model for a single onboarding slide.
/// No Freezed needed here — it's local/static data, not API-driven.
class OnboardingSlideModel {
  const OnboardingSlideModel({
    required this.assetPath,
    required this.title,
    required this.subtitle,
  });

  /// Path to the SVG illustration asset.
  final String assetPath;

  /// Bold heading displayed below the illustration.
  final String title;

  /// Lighter descriptive text below the title.
  final String subtitle;
}

/// The four onboarding slides for Transport Colis Maghreb.
const List<OnboardingSlideModel> kOnboardingSlides = [
  OnboardingSlideModel(
    assetPath: 'assets/icons/onboarding_book.svg',
    title: 'Book your\nshipment easily',
    subtitle:
        'Choose a trip, add your parcel\ndetails, and confirm in seconds.',
  ),
  OnboardingSlideModel(
    assetPath: 'assets/icons/onboarding_traveler.svg',
    title: 'Travelers carry\nyour shipment',
    subtitle: 'Verified delivery partners\ntransport your parcel safely.',
  ),
  OnboardingSlideModel(
    assetPath: 'assets/icons/onboarding_qr.svg',
    title: 'Secure handover\nwith QR',
    subtitle: 'Receiver scans the QR code\nto confirm delivery instantly.',
  ),
  OnboardingSlideModel(
    assetPath: 'assets/icons/onboarding_depot.svg',
    title: 'Pick up at your\nnearest depot',
    subtitle: 'Find a local depot, drop off\nor collect your parcel anytime.',
  ),
];
