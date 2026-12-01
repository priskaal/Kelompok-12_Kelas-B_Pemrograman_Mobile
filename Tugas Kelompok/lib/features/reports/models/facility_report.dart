import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Canonical report status keys (§2.1). Never store localized labels in Firestore.
enum ReportStatus {
  submitted(
    key: 'submitted',
    label: 'Diterima',
    foregroundColor: AppColors.submittedForeground,
    backgroundColor: AppColors.submittedBackground,
    icon: Icons.inbox_rounded,
  ),
  inProgress(
    key: 'in_progress',
    label: 'Diproses',
    foregroundColor: AppColors.inProgressForeground,
    backgroundColor: AppColors.inProgressBackground,
    icon: Icons.sync_rounded,
  ),
  resolved(
    key: 'resolved',
    label: 'Selesai',
    foregroundColor: AppColors.resolvedForeground,
    backgroundColor: AppColors.resolvedBackground,
    icon: Icons.check_circle_rounded,
  );

  const ReportStatus({
    required this.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.icon,
  });

  final String key;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final IconData icon;

  int get stepIndex => switch (this) {
    ReportStatus.submitted => 0,
    ReportStatus.inProgress => 1,
    ReportStatus.resolved => 2,
  };

  static ReportStatus fromKey(String? raw) {
    for (final status in ReportStatus.values) {
      if (status.key == raw) return status;
    }
    throw FormatException('Status laporan tidak dikenal: $raw');
  }
}

/// Canonical facility category keys (§2.1).
enum ReportCategory {
  electronics('electronics', 'Elektronik', Icons.devices_rounded),
  electrical('electrical', 'Kelistrikan', Icons.electrical_services_rounded),
  furniture('furniture', 'Furnitur', Icons.chair_rounded),
  cleanliness('cleanliness', 'Kebersihan', Icons.cleaning_services_rounded),
  sanitation('sanitation', 'Sanitasi', Icons.water_drop_rounded),
  infrastructure('infrastructure', 'Infrastruktur', Icons.apartment_rounded),
  other('other', 'Lainnya', Icons.more_horiz_rounded);

  const ReportCategory(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;

  static ReportCategory fromKey(String? raw) {
    for (final category in ReportCategory.values) {
      if (category.key == raw) return category;
    }
    return ReportCategory.other;
  }
}

/// Domain model representing a document in `reports/{reportId}`.
class FacilityReport {
  const FacilityReport({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.reporterName,
    this.photoBase64,
    this.isAnonymous = false,
    this.latitude,
    this.longitude,
    this.address,
    this.resolutionPhotoBase64,
  });

  final String id;
  final String userId;
  final String title;
  final ReportCategory category;
  final String location;
  final String description;
  final ReportStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? reporterName;
  final String? photoBase64;
  final bool isAnonymous;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? resolutionPhotoBase64;

  bool get hasCoordinates => latitude != null && longitude != null;

  String? get googleMapsUrl => hasCoordinates
      ? 'https://www.google.com/maps?q=$latitude,$longitude'
      : null;

  FacilityReport copyWith({
    ReportStatus? status,
    DateTime? updatedAt,
    String? reporterName,
    String? photoBase64,
    bool? isAnonymous,
    double? latitude,
    double? longitude,
    String? address,
    String? resolutionPhotoBase64,
  }) {
    return FacilityReport(
      id: id,
      userId: userId,
      title: title,
      category: category,
      location: location,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reporterName: reporterName ?? this.reporterName,
      photoBase64: photoBase64 ?? this.photoBase64,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      resolutionPhotoBase64:
          resolutionPhotoBase64 ?? this.resolutionPhotoBase64,
    );
  }
}

/// Payload for creating a new report; owner and initial status are enforced by repository/rules.
class ReportDraft {
  const ReportDraft({
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    this.photoBase64,
    this.isAnonymous = false,
    this.latitude,
    this.longitude,
    this.address,
  });

  final String title;
  final ReportCategory category;
  final String location;
  final String description;
  final String? photoBase64;
  final bool isAnonymous;
  final double? latitude;
  final double? longitude;
  final String? address;
}
