import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

/// vCard category types
enum VCardCategory {
  business('Business', Icons.business_center_rounded, Color(0xFF1E88E5)),
  personal('Personal', Icons.person_rounded, Color(0xFF43A047)),
  family('Family', Icons.family_restroom_rounded, Color(0xFFE53935)),
  friends('Friends', Icons.people_rounded, Color(0xFFFFB300)),
  work('Work', Icons.work_rounded, Color(0xFF8E24AA)),
  client('Client', Icons.handshake_rounded, Color(0xFF00ACC1)),
  vendor('Vendor', Icons.store_rounded, Color(0xFFFF6F00)),
  other('Other', Icons.category_rounded, Color(0xFF757575));

  final String label;
  final IconData icon;
  final Color color;

  const VCardCategory(this.label, this.icon, this.color);

  /// Get category from string
  static VCardCategory fromString(String? value) {
    if (value == null) return VCardCategory.personal;
    try {
      return VCardCategory.values.firstWhere(
        (cat) => cat.name == value,
        orElse: () => VCardCategory.personal,
      );
    } catch (e) {
      return VCardCategory.personal;
    }
  }

  /// Get display name
  String get displayName => label;

  /// Get color with opacity
  Color withOpacity(double opacity) => color.withOpacity(opacity);
}

/// Model representing a digital business card (vCard)
/// Follows vCard 3.0 specification
class VCard {
  final String id;
  final String firstName;
  final String lastName;
  final String? organization;
  final String? title;
  final String? phoneNumber;
  final String? email;
  final String? website;
  final String? address;
  final String? notes;
  final String? photoPath;
  final VCardCategory category; // NEW
  final DateTime createdAt;
  final DateTime updatedAt;

  VCard({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.organization,
    this.title,
    this.phoneNumber,
    this.email,
    this.website,
    this.address,
    this.notes,
    this.photoPath,
    this.category = VCardCategory.personal, // NEW - Default to personal
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get full name
  String get fullName => '$firstName $lastName'.trim();

  /// Check if vCard has a photo
  bool get hasPhoto => photoPath != null && photoPath!.isNotEmpty;

  /// Convert vCard to VCF format string
  String toVCF() {
    final buffer = StringBuffer();
    buffer.writeln('BEGIN:VCARD');
    buffer.writeln('VERSION:3.0');
    buffer.writeln('FN:$fullName');
    buffer.writeln('N:$lastName;$firstName;;;');

    if (organization != null && organization!.isNotEmpty) {
      buffer.writeln('ORG:$organization');
    }

    if (title != null && title!.isNotEmpty) {
      buffer.writeln('TITLE:$title');
    }

    if (phoneNumber != null && phoneNumber!.isNotEmpty) {
      buffer.writeln('TEL;TYPE=CELL:$phoneNumber');
    }

    if (email != null && email!.isNotEmpty) {
      buffer.writeln('EMAIL;TYPE=INTERNET:$email');
    }

    if (website != null && website!.isNotEmpty) {
      buffer.writeln('URL:$website');
    }

    if (address != null && address!.isNotEmpty) {
      buffer.writeln('ADR;TYPE=WORK:;;$address;;;;');
    }

    if (notes != null && notes!.isNotEmpty) {
      buffer.writeln('NOTE:$notes');
    }

    // Add category
    buffer.writeln('CATEGORIES:${category.label}');

    // Add photo if available (for file exports, not QR codes)
    if (hasPhoto) {
      try {
        final file = File(photoPath!);
        if (file.existsSync()) {
          final bytes = file.readAsBytesSync();
          final base64Image = base64Encode(bytes);

          // Only add photo if it's not too large (max ~50KB)
          if (base64Image.length < 50000) {
            buffer.writeln('PHOTO;ENCODING=BASE64;TYPE=JPEG:$base64Image');
          }
        }
      } catch (e) {
        // Skip photo if there's an error
      }
    }

    buffer.writeln('REV:${updatedAt.toIso8601String()}');
    buffer.writeln('END:VCARD');

    return buffer.toString();
  }

  /// Convert vCard to VCF format string (without photo for QR codes)
  String toVCFWithoutPhoto() {
    final buffer = StringBuffer();
    buffer.writeln('BEGIN:VCARD');
    buffer.writeln('VERSION:3.0');
    buffer.writeln('FN:$fullName');
    buffer.writeln('N:$lastName;$firstName;;;');

    if (organization != null && organization!.isNotEmpty) {
      buffer.writeln('ORG:$organization');
    }

    if (title != null && title!.isNotEmpty) {
      buffer.writeln('TITLE:$title');
    }

    if (phoneNumber != null && phoneNumber!.isNotEmpty) {
      buffer.writeln('TEL;TYPE=CELL:$phoneNumber');
    }

    if (email != null && email!.isNotEmpty) {
      buffer.writeln('EMAIL;TYPE=INTERNET:$email');
    }

    if (website != null && website!.isNotEmpty) {
      buffer.writeln('URL:$website');
    }

    if (address != null && address!.isNotEmpty) {
      final addr = address!.length > 100
          ? address!.substring(0, 100)
          : address!;
      buffer.writeln('ADR;TYPE=WORK:;;$addr;;;;');
    }

    // Add category
    buffer.writeln('CATEGORIES:${category.label}');

    buffer.writeln('END:VCARD');

    return buffer.toString();
  }

  /// Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'organization': organization,
      'title': title,
      'phoneNumber': phoneNumber,
      'email': email,
      'website': website,
      'address': address,
      'notes': notes,
      'photoPath': photoPath,
      'category': category.name, // NEW
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory VCard.fromJson(Map<String, dynamic> json) {
    return VCard(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      organization: json['organization'] as String?,
      title: json['title'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      photoPath: json['photoPath'] as String?,
      category: VCardCategory.fromString(json['category'] as String?), // NEW
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Create a copy with updated fields
  VCard copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? organization,
    String? title,
    String? phoneNumber,
    String? email,
    String? website,
    String? address,
    String? notes,
    String? photoPath,
    VCardCategory? category, // NEW
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VCard(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      organization: organization ?? this.organization,
      title: title ?? this.title,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
      category: category ?? this.category, // NEW
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'VCard(id: $id, name: $fullName, category: ${category.label})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VCard && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
