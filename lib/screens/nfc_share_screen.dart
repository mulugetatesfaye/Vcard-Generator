import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/vcard_model.dart';
import '../services/nfc_service.dart';
import '../widgets/nfc_animation_widget.dart';

/// Beautiful NFC sharing screen
class NFCShareScreen extends StatefulWidget {
  final VCard vcard;

  const NFCShareScreen({super.key, required this.vcard});

  @override
  State<NFCShareScreen> createState() => _NFCShareScreenState();
}

class _NFCShareScreenState extends State<NFCShareScreen> {
  final NFCService _nfcService = NFCService();
  bool _isScanning = false;
  String? _errorMessage;
  String? _successMessage;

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

    _startSharing();
  }

  void _startSharing() {
    _nfcService.startSharing(
      vcard: widget.vcard,
      onSessionStarted: () {
        if (mounted) {
          setState(() {
            _isScanning = true;
            _errorMessage = null;
            _successMessage = null;
          });
        }
      },
      onSuccess: (message) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _successMessage = message;
          });

          // Auto-close after success
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) Navigator.pop(context, true);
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
        title: const Text('Share via NFC'),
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Contact Info Card
              _ContactCard(vcard: widget.vcard),

              const SizedBox(height: 40),

              // NFC Animation
              if (_successMessage == null && _errorMessage == null)
                NFCAnimationWidget(
                  isScanning: _isScanning,
                  size: 200,
                ).animate().fadeIn(duration: 600.ms).scale(),

              // Success State
              if (_successMessage != null)
                _SuccessWidget(
                  message: _successMessage!,
                ).animate().fadeIn().scale(begin: const Offset(0.8, 0.8)),

              // Error State
              if (_errorMessage != null)
                _ErrorWidget(
                  message: _errorMessage!,
                  onRetry: () {
                    setState(() {
                      _errorMessage = null;
                    });
                    _startSharing();
                  },
                ).animate().shake(),

              const SizedBox(height: 32),

              // Instructions
              if (_isScanning && _errorMessage == null)
                _InstructionsWidget(
                  vcard: widget.vcard,
                ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 24),

              // Platform-specific tips
              _PlatformTips(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contact info card
class _ContactCard extends StatelessWidget {
  final VCard vcard;

  const _ContactCard({required this.vcard});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [colorScheme.primary, colorScheme.tertiary],
              ),
            ),
            child: Center(
              child: Text(
                vcard.firstName[0].toUpperCase() +
                    vcard.lastName[0].toUpperCase(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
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
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ],

          if (vcard.organization != null) ...[
            const SizedBox(height: 2),
            Text(
              vcard.organization!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimaryContainer.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Instructions widget
class _InstructionsWidget extends StatelessWidget {
  final VCard vcard;

  const _InstructionsWidget({required this.vcard});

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
                'Hold devices close together',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Back-to-back or touching',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Steps
        _StepTile(
          number: 1,
          title: 'Keep this screen open',
          icon: Icons.screen_lock_portrait,
        ),
        const SizedBox(height: 12),
        _StepTile(
          number: 2,
          title: 'Ask recipient to open NFC receive',
          icon: Icons.nfc,
        ),
        const SizedBox(height: 12),
        _StepTile(
          number: 3,
          title: 'Touch phones back-to-back',
          icon: Icons.touch_app,
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  final int number;
  final String title;
  final IconData icon;

  const _StepTile({
    required this.number,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colorScheme.primary, colorScheme.tertiary],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Success widget
class _SuccessWidget extends StatelessWidget {
  final String message;

  const _SuccessWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        ),
        const SizedBox(height: 20),
        Text(
          'Success!',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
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

/// Platform-specific tips
class _PlatformTips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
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
              Icon(Icons.info_outline, size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Tips',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _TipItem(text: 'Remove phone cases for better connection'),
          _TipItem(text: 'Hold phones still for 2-3 seconds'),
          _TipItem(text: 'Make sure NFC is enabled in settings'),
          _TipItem(text: 'Some devices need back-to-back contact'),
        ],
      ),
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
