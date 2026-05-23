import 'package:flutter/material.dart';

/// Represents a single KYC document slot.
class KycDocument {
  KycDocument({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconData,
    required this.uploadButtonLabel,
    this.isRequired = true,
    this.pickedFileName,
    this.pickedFilePath,
    this.pickedFileBytes,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData iconData;
  final String uploadButtonLabel;
  final bool isRequired;

  /// Set after the user picks a file via image_picker / file_picker
  String? pickedFileName;
  String? pickedFilePath;
  Object? pickedFileBytes; // Uint8List in real impl

  bool get isUploaded => pickedFileName != null;

  KycDocument copyWith({
    String? pickedFileName,
    String? pickedFilePath,
    Object? pickedFileBytes,
  }) {
    return KycDocument(
      id: id,
      title: title,
      subtitle: subtitle,
      iconData: iconData,
      uploadButtonLabel: uploadButtonLabel,
      isRequired: isRequired,
      pickedFileName: pickedFileName ?? this.pickedFileName,
      pickedFilePath: pickedFilePath ?? this.pickedFilePath,
      pickedFileBytes: pickedFileBytes ?? this.pickedFileBytes,
    );
  }
}

/// Factory — canonical document list for delivery partner KYC.
/// Field IDs match the API multipart form field names for POST /kyc/submit.
List<KycDocument> buildKycDocuments() => [
  // ── Required ──────────────────────────────
  KycDocument(
    id: 'idDocument',
    title: 'ID Card or Passport',
    subtitle: 'Clear photo of your government-issued ID',
    iconData: Icons.badge_outlined,
    uploadButtonLabel: 'Upload ID Card or Passport',
    isRequired: true,
  ),
  KycDocument(
    id: 'selfie',
    title: 'Selfie Photo',
    subtitle: 'A clear selfie holding your ID document',
    iconData: Icons.face_outlined,
    uploadButtonLabel: 'Upload Selfie',
    isRequired: true,
  ),

  // ── Optional ──────────────────────────────
  KycDocument(
    id: 'license',
    title: 'Driver License or KBIS',
    subtitle: "Valid driver's license OR company\nregistration (KBIS)",
    iconData: Icons.credit_card_outlined,
    uploadButtonLabel: 'Upload Driver License or KBIS',
    isRequired: false,
  ),
  KycDocument(
    id: 'insurance',
    title: 'RC Pro Insurance',
    subtitle: 'Professional liability insurance or equivalent',
    iconData: Icons.shield_outlined,
    uploadButtonLabel: 'Upload RC Pro Insurance',
    isRequired: false,
  ),
  KycDocument(
    id: 'officialCompanyProof',
    title: 'Company Registration Proof',
    subtitle: 'KBIS extract or equivalent official document',
    iconData: Icons.business_outlined,
    uploadButtonLabel: 'Upload Company Proof',
    isRequired: false,
  ),
];
