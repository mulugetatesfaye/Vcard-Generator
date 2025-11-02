import 'package:flutter/material.dart';

class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String? jobTitle;
  final String? company;
  final String? email;
  final String? phone;
  final String? website;
  final String? address;
  final String? photoPath;
  final BusinessCardTheme cardTheme;
  final DateTime createdAt;
  final DateTime updatedAt;

  // NEW: Advanced customization options
  final Color? customPrimaryColor;
  final Color? customAccentColor;
  final bool showQROnCard;
  final bool showPhotoOnCard;
  final String cardLayout; // 'standard', 'compact', 'detailed'

  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.jobTitle,
    this.company,
    this.email,
    this.phone,
    this.website,
    this.address,
    this.photoPath,
    this.cardTheme = BusinessCardTheme.modern,
    required this.createdAt,
    required this.updatedAt,
    // NEW defaults
    this.customPrimaryColor,
    this.customAccentColor,
    this.showQROnCard = true,
    this.showPhotoOnCard = true,
    this.cardLayout = 'standard',
  });

  String get fullName => '$firstName $lastName';

  bool get isComplete =>
      firstName.isNotEmpty &&
      lastName.isNotEmpty &&
      (email != null || phone != null);

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? jobTitle,
    String? company,
    String? email,
    String? phone,
    String? website,
    String? address,
    String? photoPath,
    BusinessCardTheme? cardTheme,
    Color? customPrimaryColor,
    Color? customAccentColor,
    bool? showQROnCard,
    bool? showPhotoOnCard,
    String? cardLayout,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      address: address ?? this.address,
      photoPath: photoPath ?? this.photoPath,
      cardTheme: cardTheme ?? this.cardTheme,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      customPrimaryColor: customPrimaryColor ?? this.customPrimaryColor,
      customAccentColor: customAccentColor ?? this.customAccentColor,
      showQROnCard: showQROnCard ?? this.showQROnCard,
      showPhotoOnCard: showPhotoOnCard ?? this.showPhotoOnCard,
      cardLayout: cardLayout ?? this.cardLayout,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'jobTitle': jobTitle,
      'company': company,
      'email': email,
      'phone': phone,
      'website': website,
      'address': address,
      'photoPath': photoPath,
      'cardTheme': cardTheme.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      // NEW
      'customPrimaryColor': customPrimaryColor?.value,
      'customAccentColor': customAccentColor?.value,
      'showQROnCard': showQROnCard,
      'showPhotoOnCard': showPhotoOnCard,
      'cardLayout': cardLayout,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      jobTitle: json['jobTitle'],
      company: json['company'],
      email: json['email'],
      phone: json['phone'],
      website: json['website'],
      address: json['address'],
      photoPath: json['photoPath'],
      cardTheme: BusinessCardTheme.values.firstWhere(
        (e) => e.name == json['cardTheme'],
        orElse: () => BusinessCardTheme.modern,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      // NEW
      customPrimaryColor: json['customPrimaryColor'] != null
          ? Color(json['customPrimaryColor'] as int)
          : null,
      customAccentColor: json['customAccentColor'] != null
          ? Color(json['customAccentColor'] as int)
          : null,
      showQROnCard: json['showQROnCard'] ?? true,
      showPhotoOnCard: json['showPhotoOnCard'] ?? true,
      cardLayout: json['cardLayout'] ?? 'standard',
    );
  }

  // Empty profile for new users
  factory UserProfile.empty() {
    final now = DateTime.now();
    return UserProfile(
      id: 'user_profile',
      firstName: '',
      lastName: '',
      createdAt: now,
      updatedAt: now,
      showQROnCard: true,
      showPhotoOnCard: true,
      cardLayout: 'standard',
    );
  }
}

enum BusinessCardTheme { modern, classic, minimal, gradient, dark, elegant }

extension BusinessCardThemeExtension on BusinessCardTheme {
  String get displayName {
    switch (this) {
      case BusinessCardTheme.modern:
        return 'Modern';
      case BusinessCardTheme.classic:
        return 'Classic';
      case BusinessCardTheme.minimal:
        return 'Minimal';
      case BusinessCardTheme.gradient:
        return 'Gradient';
      case BusinessCardTheme.dark:
        return 'Dark';
      case BusinessCardTheme.elegant:
        return 'Elegant';
    }
  }

  IconData get icon {
    switch (this) {
      case BusinessCardTheme.modern:
        return Icons.auto_awesome;
      case BusinessCardTheme.classic:
        return Icons.business_center;
      case BusinessCardTheme.minimal:
        return Icons.minimize;
      case BusinessCardTheme.gradient:
        return Icons.gradient;
      case BusinessCardTheme.dark:
        return Icons.dark_mode;
      case BusinessCardTheme.elegant:
        return Icons.diamond;
    }
  }
}
