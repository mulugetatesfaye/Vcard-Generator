import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vcard_generator/widgets/proximity_share_sheet.dart';
import '../models/vcard_model.dart';
import '../services/vcard_service.dart';
import '../widgets/loading_indicator.dart';
import 'create_vcard_screen.dart';

/// Clean, professional vCard preview screen
class PreviewScreen extends StatefulWidget {
  final String vcardId;

  const PreviewScreen({super.key, required this.vcardId});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isExporting = false;

  Future<void> _shareNearby(BuildContext context, VCard vcard) async {
    await ProximityShareSheet.show(context, vcard);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final vcard = context.read<VCardService>().getVCardById(widget.vcardId);

    if (vcard == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Contact Not Found')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: colorScheme.error.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'This contact no longer exists',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _navigateToEdit(context, vcard.id),
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, vcard.id),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // vCard Preview
                Screenshot(
                  controller: _screenshotController,
                  child: _CleanVCardPreview(vcard: vcard),
                ),

                // Contact Information
                _ContactInfoSection(vcard: vcard),

                // QR Code Section
                _MinimalQRSection(vcard: vcard),

                const SizedBox(height: 200),
              ],
            ),
          ),

          // Bottom Action Buttons
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomActions(
              onExportVCF: () => _exportAsVCF(context, vcard),
              onExportPNG: () => _exportAsPNG(context, vcard),
              onShare: () => _shareVCard(context, vcard),
              onShareWeb: () => _shareAsWebCard(context, vcard),
              onShareNearby: () => _shareNearby(context, vcard), // NEW
            ),
          ),

          // Loading overlay
          if (_isExporting)
            Container(
              color: Colors.black54,
              child: const LoadingIndicator(message: 'Exporting...'),
            ),
        ],
      ),
    );
  }

  void _navigateToEdit(BuildContext context, String vcardId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateVCardScreen(vcardId: vcardId),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String vcardId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: const Text(
          'Are you sure you want to delete this contact? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await context.read<VCardService>().deleteVCard(vcardId);
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Contact deleted')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: ${e.toString()}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _exportAsVCF(BuildContext context, VCard vcard) async {
    setState(() => _isExporting = true);

    try {
      final vcardService = context.read<VCardService>();
      final filePath = await vcardService.exportAsVCF(vcard);

      setState(() => _isExporting = false);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Contact saved as VCF'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => Share.shareXFiles([XFile(filePath)]),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isExporting = false);
      if (context.mounted) {
        _showErrorSnackBar(context, 'Export failed');
      }
    }
  }

  Future<void> _exportAsPNG(BuildContext context, VCard vcard) async {
    setState(() => _isExporting = true);

    try {
      final image = await _screenshotController.capture();
      if (image == null) throw Exception('Failed to capture screenshot');

      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${vcard.fullName.replaceAll(' ', '_')}.png';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(image);

      setState(() => _isExporting = false);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Contact saved as image'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => Share.shareXFiles([XFile(filePath)]),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isExporting = false);
      if (context.mounted) {
        _showErrorSnackBar(context, 'Export failed');
      }
    }
  }

  Future<void> _shareVCard(BuildContext context, VCard vcard) async {
    try {
      final vcardService = context.read<VCardService>();
      await vcardService.shareVCard(vcard);
    } catch (e) {
      if (context.mounted) {
        _showErrorSnackBar(context, 'Share failed');
      }
    }
  }

  Future<void> _shareAsWebCard(BuildContext context, VCard vcard) async {
    setState(() => _isExporting = true);

    try {
      final vcardService = context.read<VCardService>();
      await vcardService.shareAsWebCard(vcard);

      setState(() => _isExporting = false);
    } catch (e) {
      setState(() => _isExporting = false);
      if (context.mounted) {
        _showErrorSnackBar(context, 'Failed to share web card');
      }
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

/// Clean vCard preview header
class _CleanVCardPreview extends StatelessWidget {
  final VCard vcard;

  const _CleanVCardPreview({required this.vcard});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      color: colorScheme.primaryContainer,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar with photo support
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primary,
              border: Border.all(color: colorScheme.surface, width: 3),
            ),
            child: vcard.hasPhoto
                ? ClipOval(
                    child: Image.file(
                      File(vcard.photoPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildInitialsAvatar(theme, colorScheme);
                      },
                    ),
                  )
                : _buildInitialsAvatar(theme, colorScheme),
          ),

          const SizedBox(height: 16),

          // Name
          Text(
            vcard.fullName,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          if (vcard.title != null) ...[
            const SizedBox(height: 4),
            Text(
              vcard.title!,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],

          if (vcard.organization != null) ...[
            const SizedBox(height: 2),
            Text(
              vcard.organization!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Text(
        vcard.firstName[0].toUpperCase() + vcard.lastName[0].toUpperCase(),
        style: theme.textTheme.displayLarge?.copyWith(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Contact Information Section
class _ContactInfoSection extends StatelessWidget {
  final VCard vcard;

  const _ContactInfoSection({required this.vcard});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Information',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          if (vcard.phoneNumber != null)
            _InfoTile(
              icon: Icons.phone,
              label: 'Phone',
              value: vcard.phoneNumber!,
            ),

          if (vcard.email != null)
            _InfoTile(icon: Icons.email, label: 'Email', value: vcard.email!),

          if (vcard.website != null)
            _InfoTile(
              icon: Icons.language,
              label: 'Website',
              value: vcard.website!,
            ),

          if (vcard.address != null)
            _InfoTile(
              icon: Icons.location_on,
              label: 'Address',
              value: vcard.address!,
            ),

          if (vcard.notes != null) ...[
            const SizedBox(height: 8),
            _InfoTile(
              icon: Icons.note,
              label: 'Notes',
              value: vcard.notes!,
              maxLines: 3,
            ),
          ],
        ],
      ),
    );
  }
}

/// Simple info tile
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final int maxLines;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimal QR Code Section
class _MinimalQRSection extends StatelessWidget {
  final VCard vcard;

  const _MinimalQRSection({required this.vcard});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Generate lightweight VCF without photo for QR code
    final qrData = vcard.toVCFWithoutPhoto();

    // Check if data is too large for QR code
    final isTooLarge = qrData.length > 2000;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'QR Code',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isTooLarge
                ? 'Contact info too large for QR code'
                : 'Scan to save this contact',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isTooLarge
                  ? colorScheme.error
                  : colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // QR Code or Warning
          if (isTooLarge)
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorScheme.error.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.warning_rounded,
                    size: 48,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Too much data\nUse Web Card instead',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 200,
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
              ),
            ),

          if (vcard.hasPhoto && !isTooLarge) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Photo not included in QR code',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Clean bottom action buttons
/// Clean bottom action buttons
class _BottomActions extends StatelessWidget {
  final VoidCallback onExportVCF;
  final VoidCallback onExportPNG;
  final VoidCallback onShare;
  final VoidCallback onShareWeb;
  final VoidCallback onShareNearby; // NEW

  const _BottomActions({
    required this.onExportVCF,
    required this.onExportPNG,
    required this.onShare,
    required this.onShareWeb,
    required this.onShareNearby, // NEW
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Primary action row
            Row(
              children: [
                // Share Nearby
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onShareNearby,
                    icon: const Icon(Icons.contactless, size: 20),
                    label: const Text('Share Nearby'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Share Web Card
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onShareWeb,
                    icon: const Icon(Icons.language, size: 20),
                    label: const Text('Web Card'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Secondary actions row
            Row(
              children: [
                // VCF Export
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onExportVCF,
                    icon: const Icon(Icons.file_download_outlined, size: 18),
                    label: const Text('VCF'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // PNG Export
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onExportPNG,
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: const Text('PNG'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Standard Share
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onShare,
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
