import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';
import '../models/vcard_model.dart';
import 'package:uuid/uuid.dart';

/// Service for NFC-based vCard sharing using latest API
class NFCService {
  static final NFCService _instance = NFCService._internal();
  factory NFCService() => _instance;
  NFCService._internal();

  NfcAvailability _availability = NfcAvailability.unsupported;
  bool _isScanning = false;

  /// Check if NFC is available on the device
  Future<bool> isNFCAvailable() async {
    try {
      _availability = await NfcManager.instance.checkAvailability();
      return _availability == NfcAvailability.enabled;
    } catch (e) {
      debugPrint('Error checking NFC availability: $e');
      return false;
    }
  }

  /// Get NFC availability status
  Future<NfcAvailability> getNFCAvailability() async {
    _availability = await NfcManager.instance.checkAvailability();
    return _availability;
  }

  /// Get user-friendly NFC status message
  Future<String> getNFCStatusMessage() async {
    final availability = await getNFCAvailability();

    switch (availability) {
      case NfcAvailability.enabled:
        return 'NFC is ready to use';
      case NfcAvailability.disabled:
        return 'NFC is disabled. Please enable it in settings';
      case NfcAvailability.unsupported:
        return 'NFC is not supported on this device';
      default:
        return 'NFC status unknown';
    }
  }

  /// Start NFC session to share a vCard
  Future<void> startSharing({
    required VCard vcard,
    required Function() onSessionStarted,
    required Function(String) onSuccess,
    required Function(String) onError,
    required Function() onCancelled,
  }) async {
    try {
      final availability = await getNFCAvailability();

      if (availability != NfcAvailability.enabled) {
        onError(await getNFCStatusMessage());
        return;
      }

      _isScanning = true;
      onSessionStarted();

      // Prepare vCard data as NDEF message
      final vcardData = vcard.toVCFWithoutPhoto();
      final ndefMessage = _createNdefMessage(vcardData);

      try {
        await NfcManager.instance.startSession(
          pollingOptions: {
            NfcPollingOption.iso14443,
            NfcPollingOption.iso15693,
          },
          onDiscovered: (NfcTag tag) async {
            try {
              // Try to get NDEF handler from tag
              final ndef = Ndef.from(tag);

              if (ndef == null) {
                _isScanning = false;
                onError('Tag is not NDEF compatible');
                await _stopSessionWithError('Tag not compatible');
                return;
              }

              // Check if writable
              if (!ndef.isWritable) {
                _isScanning = false;
                onError('Tag is read-only');
                await _stopSessionWithError('Tag is read-only');
                return;
              }

              // Check capacity
              final dataSize = _calculateNdefMessageSize(ndefMessage);
              if (ndef.maxSize < dataSize) {
                _isScanning = false;
                onError('Tag capacity too small');
                await _stopSessionWithError('Tag too small');
                return;
              }

              // Write the vCard to tag
              await ndef.write(message: ndefMessage);

              // Success!
              _isScanning = false;
              onSuccess('Contact shared successfully!');
              await _stopSessionWithSuccess('Contact shared!');
            } catch (e) {
              debugPrint('Error writing NFC: $e');
              _isScanning = false;
              onError('Failed to write: ${e.toString()}');
              await _stopSessionWithError('Write failed');
            }
          },
        );
      } catch (e) {
        _isScanning = false;

        // Check if user cancelled
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('cancel') || errorStr.contains('user')) {
          onCancelled();
        } else {
          onError('NFC session error: ${e.toString()}');
        }
      }
    } catch (e) {
      debugPrint('Error starting NFC session: $e');
      _isScanning = false;
      onError('Failed to start NFC: ${e.toString()}');
    }
  }

  /// Start NFC session to receive a vCard
  Future<void> startReceiving({
    required Function() onSessionStarted,
    required Function(VCard) onReceived,
    required Function(String) onError,
    required Function() onCancelled,
  }) async {
    try {
      final availability = await getNFCAvailability();

      if (availability != NfcAvailability.enabled) {
        onError(await getNFCStatusMessage());
        return;
      }

      _isScanning = true;
      onSessionStarted();

      try {
        await NfcManager.instance.startSession(
          pollingOptions: {
            NfcPollingOption.iso14443,
            NfcPollingOption.iso15693,
          },
          onDiscovered: (NfcTag tag) async {
            try {
              // Try to get NDEF handler from tag
              final ndef = Ndef.from(tag);

              if (ndef == null) {
                _isScanning = false;
                onError('No NDEF data found');
                await _stopSessionWithError('No data found');
                return;
              }

              // Read cached NDEF message
              final ndefMessage = ndef.cachedMessage;

              if (ndefMessage == null || ndefMessage.records.isEmpty) {
                _isScanning = false;
                onError('Tag is empty');
                await _stopSessionWithError('Tag is empty');
                return;
              }

              // Parse NDEF records to find vCard
              for (var record in ndefMessage.records) {
                final vcard = _parseNdefRecord(record);

                if (vcard != null) {
                  _isScanning = false;
                  onReceived(vcard);
                  await _stopSessionWithSuccess('Contact received!');
                  return;
                }
              }

              // No vCard found
              _isScanning = false;
              onError('No contact data found on tag');
              await _stopSessionWithError('No contact found');
            } catch (e) {
              debugPrint('Error reading NFC: $e');
              _isScanning = false;
              onError('Failed to read: ${e.toString()}');
              await _stopSessionWithError('Read failed');
            }
          },
        );
      } catch (e) {
        _isScanning = false;

        // Check if user cancelled
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('cancel') || errorStr.contains('user')) {
          onCancelled();
        } else {
          onError('NFC session error: ${e.toString()}');
        }
      }
    } catch (e) {
      debugPrint('Error starting NFC session: $e');
      _isScanning = false;
      onError('Failed to start NFC: ${e.toString()}');
    }
  }

  /// Stop current NFC session with success message
  Future<void> _stopSessionWithSuccess(String message) async {
    try {
      if (Platform.isIOS) {
        await NfcManager.instance.stopSession(alertMessageIos: message);
      } else {
        await NfcManager.instance.stopSession();
      }
    } catch (e) {
      debugPrint('Error stopping NFC session: $e');
    }
  }

  /// Stop current NFC session with error message
  Future<void> _stopSessionWithError(String message) async {
    try {
      if (Platform.isIOS) {
        await NfcManager.instance.stopSession(errorMessageIos: message);
      } else {
        await NfcManager.instance.stopSession();
      }
    } catch (e) {
      debugPrint('Error stopping NFC session: $e');
    }
  }

  /// Stop current NFC session (public method)
  Future<void> stopSession({String? message}) async {
    try {
      _isScanning = false;
      if (Platform.isIOS && message != null) {
        await NfcManager.instance.stopSession(alertMessageIos: message);
      } else {
        await NfcManager.instance.stopSession();
      }
    } catch (e) {
      debugPrint('Error stopping NFC session: $e');
    }
  }

  /// Create NDEF message from vCard string
  NdefMessage _createNdefMessage(String vcardData) {
    // Create MIME type record for vCard
    final payload = Uint8List.fromList(utf8.encode(vcardData));

    // NDEF Record structure for MIME type
    // TNF = 0x02 (MIME type)
    final record = NdefRecord(
      typeNameFormat: TypeNameFormat.media, // TNF for MIME type
      type: Uint8List.fromList(utf8.encode('text/x-vcard')),
      identifier: Uint8List(0),
      payload: payload,
    );

    return NdefMessage(records: [record]);
  }

  /// Calculate NDEF message size in bytes
  int _calculateNdefMessageSize(NdefMessage message) {
    int size = 0;
    for (var record in message.records) {
      size += record.byteLength;
    }
    return size;
  }

  /// Parse NDEF record to VCard
  VCard? _parseNdefRecord(NdefRecord record) {
    try {
      // TNF values:
      // 0x00 = Empty
      // 0x01 = Well-known (NFC Forum)
      // 0x02 = MIME type
      // 0x03 = Absolute URI
      // 0x04 = External type
      final tnf = record.typeNameFormat;

      // Handle MIME type records (0x02)
      if (tnf == 0x02) {
        try {
          final mimeType = utf8.decode(record.type);

          if (mimeType.toLowerCase().contains('vcard') ||
              mimeType.toLowerCase().contains('vcf')) {
            // Decode payload
            final vcardText = utf8.decode(record.payload);
            return _parseVCardText(vcardText);
          }
        } catch (e) {
          debugPrint('Error decoding MIME type: $e');
        }
      }

      // Handle well-known type records (0x01)
      if (tnf == 0x01) {
        try {
          // Check if it's a text record (type = 'T')
          if (record.type.length == 1 && record.type[0] == 0x54) {
            // Text record format: [status byte][lang code][text]
            final payload = record.payload;
            if (payload.isEmpty) return null;

            final statusByte = payload[0];
            final langCodeLength = statusByte & 0x3F;

            if (payload.length < 1 + langCodeLength) return null;

            final textBytes = payload.sublist(1 + langCodeLength);
            final text = utf8.decode(textBytes);

            if (text.contains('BEGIN:VCARD')) {
              return _parseVCardText(text);
            }
          }
        } catch (e) {
          debugPrint('Error parsing well-known record: $e');
        }
      }

      // Try to decode payload as UTF-8 anyway (last resort)
      try {
        final text = utf8.decode(record.payload);
        if (text.contains('BEGIN:VCARD')) {
          return _parseVCardText(text);
        }
      } catch (e) {
        debugPrint('Payload is not UTF-8 text');
      }

      return null;
    } catch (e) {
      debugPrint('Error parsing NDEF record: $e');
      return null;
    }
  }

  /// Parse vCard text to VCard object
  VCard _parseVCardText(String vcardText) {
    final lines = vcardText.split('\n');
    String? firstName;
    String? lastName;
    String? organization;
    String? title;
    String? phoneNumber;
    String? email;
    String? website;
    String? address;
    String? notes;
    VCardCategory category = VCardCategory.personal;

    for (var line in lines) {
      final trimmed = line.trim();

      if (trimmed.startsWith('FN:')) {
        final fullName = trimmed.substring(3);
        final parts = fullName.split(' ');
        if (parts.isNotEmpty) firstName = parts.first;
        if (parts.length > 1) lastName = parts.last;
      } else if (trimmed.startsWith('N:')) {
        final parts = trimmed.substring(2).split(';');
        if (parts.isNotEmpty && parts[0].isNotEmpty) lastName = parts[0];
        if (parts.length > 1 && parts[1].isNotEmpty) firstName = parts[1];
      } else if (trimmed.startsWith('ORG:')) {
        organization = trimmed.substring(4);
      } else if (trimmed.startsWith('TITLE:')) {
        title = trimmed.substring(6);
      } else if (trimmed.startsWith('TEL')) {
        phoneNumber = trimmed.split(':').last;
      } else if (trimmed.startsWith('EMAIL')) {
        email = trimmed.split(':').last;
      } else if (trimmed.startsWith('URL:')) {
        website = trimmed.substring(4);
      } else if (trimmed.startsWith('ADR')) {
        final addr = trimmed.split(':').last;
        address = addr.replaceAll(';;', '').replaceAll(';', ', ');
      } else if (trimmed.startsWith('NOTE:')) {
        notes = trimmed.substring(5);
      } else if (trimmed.startsWith('CATEGORIES:')) {
        final categoryStr = trimmed.substring(11);
        category = VCardCategory.fromString(categoryStr);
      }
    }

    final now = DateTime.now();
    return VCard(
      id: const Uuid().v4(),
      firstName: firstName ?? 'Unknown',
      lastName: lastName ?? 'Contact',
      organization: organization,
      title: title,
      phoneNumber: phoneNumber,
      email: email,
      website: website,
      address: address,
      notes: notes,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Check if currently scanning
  bool get isScanning => _isScanning;

  /// Get current availability
  NfcAvailability get availability => _availability;

  /// Check if NFC is enabled
  bool get isEnabled => _availability == NfcAvailability.enabled;
}
