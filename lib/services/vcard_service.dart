import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../models/vcard_model.dart';
import '../utils/exceptions.dart';
import 'web_card_service.dart';

/// Service class for managing vCard operations
/// Handles CRUD operations, storage, and export functionality
class VCardService extends ChangeNotifier {
  static const String _storageKey = 'vcards';
  final List<VCard> _vcards = [];
  bool _isLoading = false;
  String? _error;

  List<VCard> get vcards => List.unmodifiable(_vcards);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasVCards => _vcards.isNotEmpty;

  /// Initialize service and load saved vCards
  Future<void> initialize() async {
    await loadVCards();
  }

  /// Load vCards from local storage
  Future<void> loadVCards() async {
    try {
      _setLoading(true);
      _clearError();

      final prefs = await SharedPreferences.getInstance();
      final String? vcardsJson = prefs.getString(_storageKey);

      if (vcardsJson != null && vcardsJson.isNotEmpty) {
        final List<dynamic> decoded = json.decode(vcardsJson);
        _vcards.clear();
        _vcards.addAll(
          decoded.map((json) => VCard.fromJson(json as Map<String, dynamic>)),
        );

        // Sort by updated date (most recent first)
        _vcards.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      }

      _setLoading(false);
    } catch (e) {
      _setError('Failed to load vCards: ${e.toString()}');
      _setLoading(false);
      throw StorageException(
        'Failed to load vCards from storage',
        originalError: e,
      );
    }
  }

  /// Save vCards to local storage
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList = _vcards
          .map((vcard) => vcard.toJson())
          .toList();
      final String encoded = json.encode(jsonList);
      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      throw StorageException(
        'Failed to save vCards to storage',
        originalError: e,
      );
    }
  }

  /// Create a new vCard
  Future<VCard> createVCard({
    required String firstName,
    required String lastName,
    String? organization,
    String? title,
    String? phoneNumber,
    String? email,
    String? website,
    String? address,
    String? notes,
    String? photoPath,
    VCardCategory category = VCardCategory.personal, // NEW
  }) async {
    try {
      _clearError();

      final now = DateTime.now();
      final vcard = VCard(
        id: const Uuid().v4(),
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        organization: organization?.trim(),
        title: title?.trim(),
        phoneNumber: phoneNumber?.trim(),
        email: email?.trim(),
        website: website?.trim(),
        address: address?.trim(),
        notes: notes?.trim(),
        photoPath: photoPath,
        category: category, // NEW
        createdAt: now,
        updatedAt: now,
      );

      _vcards.insert(0, vcard);
      await _saveToStorage();
      notifyListeners();

      return vcard;
    } catch (e) {
      _setError('Failed to create vCard: ${e.toString()}');
      throw StorageException('Failed to create vCard', originalError: e);
    }
  }

  /// Update an existing vCard
  Future<VCard> updateVCard(
    String id, {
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
  }) async {
    try {
      _clearError();

      final index = _vcards.indexWhere((v) => v.id == id);
      if (index == -1) {
        throw StorageException('vCard not found');
      }

      final oldVCard = _vcards[index];
      final updatedVCard = oldVCard.copyWith(
        firstName: firstName?.trim(),
        lastName: lastName?.trim(),
        organization: organization?.trim(),
        title: title?.trim(),
        phoneNumber: phoneNumber?.trim(),
        email: email?.trim(),
        website: website?.trim(),
        address: address?.trim(),
        notes: notes?.trim(),
        photoPath: photoPath,
        category: category, // NEW
        updatedAt: DateTime.now(),
      );

      _vcards[index] = updatedVCard;
      _vcards.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      await _saveToStorage();
      notifyListeners();

      return updatedVCard;
    } catch (e) {
      _setError('Failed to update vCard: ${e.toString()}');
      throw StorageException('Failed to update vCard', originalError: e);
    }
  }

  /// Get vCards by category
  List<VCard> getVCardsByCategory(VCardCategory category) {
    return _vcards.where((v) => v.category == category).toList();
  }

  /// Get vCards grouped by category
  Map<VCardCategory, List<VCard>> getVCardsGroupedByCategory() {
    final Map<VCardCategory, List<VCard>> grouped = {};

    for (final category in VCardCategory.values) {
      final cards = _vcards.where((v) => v.category == category).toList();
      if (cards.isNotEmpty) {
        grouped[category] = cards;
      }
    }

    return grouped;
  }

  /// Get category counts
  Map<VCardCategory, int> getCategoryCounts() {
    final Map<VCardCategory, int> counts = {};

    for (final category in VCardCategory.values) {
      final count = _vcards.where((v) => v.category == category).length;
      if (count > 0) {
        counts[category] = count;
      }
    }

    return counts;
  }

  /// Delete a vCard
  Future<void> deleteVCard(String id) async {
    try {
      _clearError();

      final initialLength = _vcards.length;
      _vcards.removeWhere((v) => v.id == id);
      if (_vcards.length == initialLength) {
        throw StorageException('vCard not found');
      }

      await _saveToStorage();
      notifyListeners();
    } catch (e) {
      _setError('Failed to delete vCard: ${e.toString()}');
      throw StorageException('Failed to delete vCard', originalError: e);
    }
  }

  /// Get a specific vCard by ID
  VCard? getVCardById(String id) {
    try {
      return _vcards.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Export vCard as VCF file
  Future<String> exportAsVCF(VCard vcard) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${vcard.fullName.replaceAll(' ', '_')}.vcf';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);

      await file.writeAsString(vcard.toVCF());

      return filePath;
    } catch (e) {
      throw ExportException('Failed to export vCard as VCF', originalError: e);
    }
  }

  /// Share vCard as VCF file
  Future<void> shareVCard(VCard vcard) async {
    try {
      final filePath = await exportAsVCF(vcard);
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Contact: ${vcard.fullName}',
        text: 'Sharing contact information for ${vcard.fullName}',
      );
    } catch (e) {
      throw ExportException('Failed to share vCard', originalError: e);
    }
  }

  /// Share vCard as web card (works for users without the app)
  Future<void> shareAsWebCard(VCard vcard) async {
    try {
      // Generate HTML web card
      final htmlPath = await WebCardService.generateWebCard(vcard);

      // Also export VCF for compatibility
      final vcfPath = await exportAsVCF(vcard);

      // Share both files
      await Share.shareXFiles(
        [XFile(htmlPath), XFile(vcfPath)],
        subject: 'Contact: ${vcard.fullName}',
        text: await WebCardService.generateShareableLink(vcard),
      );
    } catch (e) {
      throw ExportException('Failed to share web card', originalError: e);
    }
  }

  /// Clear all vCards (with confirmation)
  Future<void> clearAllVCards() async {
    try {
      _clearError();
      _vcards.clear();
      await _saveToStorage();
      notifyListeners();
    } catch (e) {
      _setError('Failed to clear vCards: ${e.toString()}');
      throw StorageException('Failed to clear vCards', originalError: e);
    }
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
