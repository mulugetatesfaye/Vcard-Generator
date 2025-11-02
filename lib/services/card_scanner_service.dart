import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/vcard_model.dart';
import 'package:uuid/uuid.dart';

/// Service for scanning business cards using ML Kit
class CardScannerService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Scan business card from image file
  Future<ScannedCardData> scanBusinessCard(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      return _parseBusinessCard(recognizedText.text);
    } catch (e) {
      throw Exception('Failed to scan business card: $e');
    }
  }

  /// Parse recognized text into structured data
  ScannedCardData _parseBusinessCard(String text) {
    final lines = text
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    String? firstName;
    String? lastName;
    String? organization;
    String? title;
    String? phoneNumber;
    String? email;
    String? website;
    String? address;

    for (var line in lines) {
      final trimmed = line.trim();

      // Email detection
      if (email == null && _isEmail(trimmed)) {
        email = trimmed;
        continue;
      }

      // Phone detection
      if (phoneNumber == null && _isPhoneNumber(trimmed)) {
        phoneNumber = _cleanPhoneNumber(trimmed);
        continue;
      }

      // Website detection
      if (website == null && _isWebsite(trimmed)) {
        website = trimmed;
        continue;
      }

      // Name detection (usually first line or has name indicators)
      if (firstName == null && _couldBeName(trimmed)) {
        final nameParts = _parseName(trimmed);
        firstName = nameParts['firstName'];
        lastName = nameParts['lastName'];
        continue;
      }

      // Title detection (common job titles)
      if (title == null && _couldBeTitle(trimmed)) {
        title = trimmed;
        continue;
      }

      // Organization detection
      if (organization == null && _couldBeOrganization(trimmed)) {
        organization = trimmed;
        continue;
      }

      // Address detection (contains street numbers or common address keywords)
      if (address == null && _couldBeAddress(trimmed)) {
        address = trimmed;
      }
    }

    return ScannedCardData(
      firstName: firstName ?? '',
      lastName: lastName ?? '',
      organization: organization,
      title: title,
      phoneNumber: phoneNumber,
      email: email,
      website: website,
      address: address,
      rawText: text,
    );
  }

  /// Check if text is an email
  bool _isEmail(String text) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      caseSensitive: false,
    );
    return emailRegex.hasMatch(text);
  }

  /// Check if text is a phone number
  bool _isPhoneNumber(String text) {
    final phoneRegex = RegExp(r'[\d\s\-\(\)\+]{10,}');
    final digitsOnly = text.replaceAll(RegExp(r'\D'), '');
    return phoneRegex.hasMatch(text) && digitsOnly.length >= 10;
  }

  /// Clean phone number
  String _cleanPhoneNumber(String phone) {
    // Keep +, digits, spaces, dashes, and parentheses
    return phone.replaceAll(RegExp(r'[^\d\s\-\(\)\+]'), '').trim();
  }

  /// Check if text is a website
  bool _isWebsite(String text) {
    final websiteRegex = RegExp(
      r'(https?://)?(www\.)?[a-zA-Z0-9-]+\.[a-zA-Z]{2,}',
      caseSensitive: false,
    );
    return websiteRegex.hasMatch(text) &&
        !text.contains('@') &&
        !text.contains(' ');
  }

  /// Check if text could be a name
  bool _couldBeName(String text) {
    // Names are usually short, contain only letters/spaces, and are at the beginning
    if (text.length > 50) return false;

    final nameRegex = RegExp(r"^[a-zA-Z\s\-'\.]+$");
    if (!nameRegex.hasMatch(text)) return false;

    // Should have at least 2 parts (first and last name)
    final parts = text.split(RegExp(r'\s+'));
    return parts.length >= 2 && parts.length <= 4;
  }

  /// Parse name into first and last
  Map<String, String?> _parseName(String name) {
    final parts = name.split(RegExp(r'\s+'));

    if (parts.isEmpty) {
      return {'firstName': null, 'lastName': null};
    }

    if (parts.length == 1) {
      return {'firstName': parts[0], 'lastName': null};
    }

    // First word is first name, last word is last name
    return {'firstName': parts.first, 'lastName': parts.last};
  }

  /// Check if text could be a job title
  bool _couldBeTitle(String text) {
    if (text.length > 100) return false;

    final titleKeywords = [
      'manager',
      'director',
      'engineer',
      'developer',
      'designer',
      'ceo',
      'cto',
      'cfo',
      'president',
      'vp',
      'vice president',
      'consultant',
      'specialist',
      'analyst',
      'coordinator',
      'lead',
      'senior',
      'junior',
      'associate',
      'assistant',
      'executive',
      'officer',
      'head',
      'chief',
      'founder',
    ];

    final lowerText = text.toLowerCase();
    return titleKeywords.any((keyword) => lowerText.contains(keyword));
  }

  /// Check if text could be an organization
  bool _couldBeOrganization(String text) {
    if (text.length > 100) return false;

    final orgIndicators = [
      'inc',
      'llc',
      'ltd',
      'corporation',
      'corp',
      'company',
      'co',
      'group',
      'solutions',
      'services',
      'technologies',
      'tech',
      'partners',
      'associates',
      'consulting',
      'enterprises',
    ];

    final lowerText = text.toLowerCase();
    return orgIndicators.any((indicator) => lowerText.contains(indicator));
  }

  /// Check if text could be an address
  bool _couldBeAddress(String text) {
    if (text.length > 200) return false;

    final addressKeywords = [
      'street',
      'st',
      'avenue',
      'ave',
      'road',
      'rd',
      'drive',
      'dr',
      'lane',
      'ln',
      'boulevard',
      'blvd',
      'suite',
      'ste',
      'floor',
      'building',
      'bldg',
      'apartment',
      'apt',
    ];

    // Check for street numbers
    final hasNumber = RegExp(r'\d+').hasMatch(text);

    final lowerText = text.toLowerCase();
    final hasAddressKeyword = addressKeywords.any(
      (keyword) => lowerText.contains(keyword),
    );

    return hasNumber && (hasAddressKeyword || text.contains(','));
  }

  /// Dispose resources
  void dispose() {
    _textRecognizer.close();
  }
}

/// Data class for scanned card information
class ScannedCardData {
  final String firstName;
  final String lastName;
  final String? organization;
  final String? title;
  final String? phoneNumber;
  final String? email;
  final String? website;
  final String? address;
  final String rawText;

  ScannedCardData({
    required this.firstName,
    required this.lastName,
    this.organization,
    this.title,
    this.phoneNumber,
    this.email,
    this.website,
    this.address,
    required this.rawText,
  });

  /// Check if scan has minimum required data
  bool get hasMinimumData => firstName.isNotEmpty || lastName.isNotEmpty;

  /// Check if scan has good quality data
  bool get hasGoodData =>
      firstName.isNotEmpty &&
      lastName.isNotEmpty &&
      (email != null || phoneNumber != null);

  /// Convert to VCard
  VCard toVCard({VCardCategory category = VCardCategory.business}) {
    final now = DateTime.now();
    return VCard(
      id: const Uuid().v4(),
      firstName: firstName.isEmpty ? 'Unknown' : firstName,
      lastName: lastName.isEmpty ? 'Contact' : lastName,
      organization: organization,
      title: title,
      phoneNumber: phoneNumber,
      email: email,
      website: website,
      address: address,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() {
    return 'ScannedCardData(name: $firstName $lastName, email: $email, phone: $phoneNumber)';
  }
}
