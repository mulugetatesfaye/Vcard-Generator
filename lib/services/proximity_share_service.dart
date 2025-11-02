import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/vcard_model.dart';
import 'web_card_service.dart';

/// Service for proximity-based sharing (QR, Nearby Share, AirDrop)
class ProximityShareService {
  /// Share using platform-specific nearby sharing (AirDrop/Nearby Share)
  static Future<void> shareNearby(VCard vcard) async {
    try {
      // Generate both HTML and VCF for maximum compatibility
      final htmlPath = await WebCardService.generateWebCard(vcard);
      final vcfPath = await _generateVCF(vcard);

      // Use platform's native nearby sharing
      final result = await Share.shareXFiles(
        [XFile(htmlPath), XFile(vcfPath)],
        subject: '📇 ${vcard.fullName}',
        text: _generateShareText(vcard),
      );

      if (result.status == ShareResultStatus.success) {
        print('Shared successfully via ${result.raw}');
      }
    } catch (e) {
      print('Error sharing nearby: $e');
      rethrow;
    }
  }

  /// Generate VCF file
  static Future<String> _generateVCF(VCard vcard) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = '${vcard.fullName.replaceAll(' ', '_')}.vcf';
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);

    await file.writeAsString(vcard.toVCF());

    return filePath;
  }

  /// Generate share text
  static String _generateShareText(VCard vcard) {
    final buffer = StringBuffer();
    buffer.writeln('📇 ${vcard.fullName}');

    if (vcard.title != null) {
      buffer.writeln('${vcard.title}');
    }

    if (vcard.organization != null) {
      buffer.writeln('${vcard.organization}');
    }

    buffer.writeln();

    if (vcard.phoneNumber != null) {
      buffer.writeln('📱 ${vcard.phoneNumber}');
    }

    if (vcard.email != null) {
      buffer.writeln('📧 ${vcard.email}');
    }

    if (vcard.website != null) {
      buffer.writeln('🌐 ${vcard.website}');
    }

    buffer.writeln();
    buffer.writeln('💾 Open the HTML file to view and save this contact!');

    return buffer.toString();
  }

  /// Get sharing instructions based on platform
  static String getSharingInstructions() {
    if (Platform.isIOS) {
      return 'The other person will receive via AirDrop. They can open the HTML file in Safari to save your contact.';
    } else if (Platform.isAndroid) {
      return 'The other person will receive via Nearby Share or Bluetooth. They can open the HTML file in any browser to save your contact.';
    } else {
      return 'Share the files with the other person. They can open the HTML file in any browser to save your contact.';
    }
  }

  /// Get platform name for display
  static String getPlatformShareName() {
    if (Platform.isIOS) {
      return 'AirDrop';
    } else if (Platform.isAndroid) {
      return 'Nearby Share';
    } else {
      return 'Share';
    }
  }
}
