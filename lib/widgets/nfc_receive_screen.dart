import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:vcard_generator/screens/preview_screen.dart';
import '../models/vcard_model.dart';
import '../services/nfc_service.dart';
import '../services/vcard_service.dart';
import '../widgets/nfc_animation_widget.dart';

/// Screen for receiving vCards via NFC
class NFCReceiveScreen extends StatefulWidget {
  const NFCReceiveScreen({super.key});

  @override
  State<NFCReceiveScreen> createState() => _NFCReceiveScreenState();
}

class _NFCReceiveScreenState extends State<NFCReceiveScreen> {
  final NFCService _nfcService = NFCService();
  bool _isScanning = false;
  String? _errorMessage;
  VCard? _receivedVCard;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _checkNFCAndStart();
  }

  Future<void> _checkNFCAndStart() async {
    final isAvailable = await _nfcService.isNFCAvailable();

    if (!isAvailable) {
      setState(() {
        _errorMessage = 'NFC is not available on this device';
      });
      return;
    }

    _startReceiving();
  }

  void _startReceiving() {
    _nfcService.startReceiving(
      onSessionStarted: () {
        if (mounted) {
          setState(() {
            _isScanning = true;
            _errorMessage = null;
            _receivedVCard = null;
          });
        }
      },
      onReceived: (vcard) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _receivedVCard = vcard;
          });
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _errorMessage = error;
          });
        }
      },
      onCancelled: () {
        if (mounted) {
          setState(() {
            _isScanning = false;
          });
        }
      },
    );
  }

  Future<void> _saveContact(VCardCategory category) async {
    if (_receivedVCard == null) return;

    setState(() => _isSaving = true);

    try {
      final vcardService = context.read<VCardService>();
      final savedCard = await vcardService.createVCard(
        firstName: _receivedVCard!.firstName,
        lastName: _receivedVCard!.lastName,
        organization: _receivedVCard!.organization,
        title: _receivedVCard!.title,
        phoneNumber: _receivedVCard!.phoneNumber,
        email: _receivedVCard!.email,
        website: _receivedVCard!.website,
        address: _receivedVCard!.address,
        notes: _receivedVCard!.notes,
        category: category,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PreviewScreen(vcardId: savedCard.id),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nfcService.stopSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Receive via NFC'),
        actions: [
          if (_isScanning)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _nfcService.stopSession(message: 'Cancelled');
                Navigator.pop(context);
              },
              tooltip: 'Cancel',
            ),
        ],
      ),
      body: SafeArea(child: _buildBody(theme, colorScheme)),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isSaving) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Saving contact...'),
          ],
        ),
      );
    }

    if (_receivedVCard != null) {
      return _ReceivedContactView(vcard: _receivedVCard!, onSave: _saveContact);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // NFC Animation
          if (_errorMessage == null)
            NFCAnimationWidget(
              isScanning: _isScanning,
              size: 200,
            ).animate().fadeIn(duration: 600.ms).scale(),

          const SizedBox(height: 40),

          // Error State
          if (_errorMessage != null)
            _ErrorWidget(
              message: _errorMessage!,
              onRetry: () {
                setState(() => _errorMessage = null);
                _startReceiving();
              },
            ).animate().shake(),

          // Instructions
          if (_isScanning && _errorMessage == null)
            _InstructionsWidget().animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }
}

/// Instructions widget
class _InstructionsWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        // Main instruction
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.primary.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(Icons.phone_android, size: 48, color: colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                'Ready to Receive',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Hold your phone close to the sender\'s device',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Tips
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.tips_and_updates,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tips for Best Results',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _TipItem(text: 'Remove phone cases if needed'),
              _TipItem(text: 'Hold phones back-to-back'),
              _TipItem(text: 'Keep still for 2-3 seconds'),
              _TipItem(text: 'Wait for vibration/sound feedback'),
            ],
          ),
        ),
      ],
    );
  }
}

class _TipItem extends StatelessWidget {
  final String text;

  const _TipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

/// Error widget
class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: colorScheme.error.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.error_outline, color: colorScheme.error, size: 60),
        ),
        const SizedBox(height: 20),
        Text(
          'Oops!',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.error,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try Again'),
        ),
      ],
    );
  }
}

/// Received contact preview
class _ReceivedContactView extends StatefulWidget {
  final VCard vcard;
  final Function(VCardCategory) onSave;

  const _ReceivedContactView({required this.vcard, required this.onSave});

  @override
  State<_ReceivedContactView> createState() => _ReceivedContactViewState();
}

class _ReceivedContactViewState extends State<_ReceivedContactView> {
  VCardCategory _selectedCategory = VCardCategory.business;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Success icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 60,
            ),
          ).animate().scale(duration: 400.ms),

          const SizedBox(height: 20),

          Text(
            'Contact Received!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),

          const SizedBox(height: 32),

          // Contact details
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.tertiary],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.vcard.firstName[0].toUpperCase() +
                          widget.vcard.lastName[0].toUpperCase(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  widget.vcard.fullName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                if (widget.vcard.title != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.vcard.title!,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ],

                if (widget.vcard.organization != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.vcard.organization!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),

                // Contact info
                if (widget.vcard.phoneNumber != null)
                  _InfoRow(icon: Icons.phone, value: widget.vcard.phoneNumber!),
                if (widget.vcard.email != null)
                  _InfoRow(icon: Icons.email, value: widget.vcard.email!),
                if (widget.vcard.website != null)
                  _InfoRow(icon: Icons.language, value: widget.vcard.website!),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Category selector
          Text(
            'Select Category',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: VCardCategory.values.take(4).map((category) {
              final isSelected = category == _selectedCategory;
              return InkWell(
                onTap: () => setState(() => _selectedCategory = category),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? category.color
                        : category.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: category.color,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        category.icon,
                        size: 18,
                        color: isSelected ? Colors.white : category.color,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category.label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : category.color,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 32),

          // Save button
          FilledButton.icon(
            onPressed: () => widget.onSave(_selectedCategory),
            icon: const Icon(Icons.save),
            label: const Text('Save Contact'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;

  const _InfoRow({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
