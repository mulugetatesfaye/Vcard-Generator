import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/user_profile.dart';
import '../screens/edit_profile_screen.dart';
import 'card_templates/modern_card.dart';
import 'card_templates/classic_card.dart';
import 'card_templates/minimal_card.dart';
import 'card_templates/gradient_card.dart';

class VirtualBusinessCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback? onTap;
  final bool showEditButton;

  const VirtualBusinessCard({
    super.key,
    required this.profile,
    this.onTap,
    this.showEditButton = true,
  });

  @override
  Widget build(BuildContext context) {
    // Get screen width for responsiveness
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      margin: EdgeInsets.only(
        left: isSmallScreen ? 12 : 16,
        right: isSmallScreen ? 12 : 16,
        bottom: isSmallScreen ? 12 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with popup menu
          Row(
            children: [
              Icon(
                Icons.credit_card,
                color: Theme.of(context).colorScheme.primary,
                size: isSmallScreen ? 20 : 24,
              ),
              SizedBox(width: isSmallScreen ? 6 : 8),
              Expanded(
                child: Text(
                  'My Business Card',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isSmallScreen ? 14 : 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showEditButton && profile.isComplete)
                _buildPopupMenu(context, isSmallScreen),
            ],
          ),
          SizedBox(height: isSmallScreen ? 8 : 12),

          // Card - Wrapped in responsive container
          LayoutBuilder(
            builder: (context, constraints) {
              return _buildCard(context, constraints.maxWidth);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPopupMenu(BuildContext context, bool isSmallScreen) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_horiz,
        color: colorScheme.onSurfaceVariant,
        size: isSmallScreen ? 20 : 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      offset: const Offset(0, 40),
      elevation: 8,
      onSelected: (value) {
        switch (value) {
          case 'edit':
            _editProfile(context);
            break;
          case 'qr':
            _viewQRCode(context);
            break;
          case 'share':
            _shareCard(context);
            break;
          case 'preview':
            _viewFullCard(context);
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'preview',
          child: Row(
            children: [
              Icon(Icons.fullscreen, size: 20, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text('View Full Card'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'qr',
          child: Row(
            children: [
              Icon(Icons.qr_code, size: 20, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text('QR Code'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'share',
          child: Row(
            children: [
              Icon(Icons.share, size: 20, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text('Share'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20, color: colorScheme.tertiary),
              const SizedBox(width: 12),
              const Text('Edit Profile'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, double maxWidth) {
    // If profile is empty, show setup card
    if (!profile.isComplete) {
      return _buildSetupCard(context, maxWidth);
    }

    // Show card based on theme with customization
    return GestureDetector(
      onTap: onTap ?? () => _viewFullCard(context),
      child: Hero(tag: 'user_business_card', child: _getCardTemplate(maxWidth)),
    );
  }

  Widget _getCardTemplate(double maxWidth) {
    // Determine if QR should be shown based on user preference AND screen size
    final bool showQR = profile.showQROnCard && maxWidth >= 320;

    switch (profile.cardTheme) {
      case BusinessCardTheme.modern:
        return ModernBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.classic:
        return ClassicBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.minimal:
        return MinimalBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.gradient:
        return GradientBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.dark:
        return ModernBusinessCard(
          profile: profile,
          isDark: true,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.elegant:
        return ClassicBusinessCard(
          profile: profile,
          isElegant: true,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
    }
  }

  Widget _buildSetupCard(BuildContext context, double maxWidth) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSmallScreen = maxWidth < 340;

    return Container(
      height: isSmallScreen ? 160 : 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_card,
                size: isSmallScreen ? 40 : 48,
                color: colorScheme.primary,
              ),
              SizedBox(height: isSmallScreen ? 8 : 12),
              Text(
                'Create Your Business Card',
                style: TextStyle(
                  fontSize: isSmallScreen ? 15 : 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'Tap to add your information',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: colorScheme.onPrimaryContainer.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profile: profile),
      ),
    );
  }

  void _viewFullCard(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullCardPreviewScreen(profile: profile),
      ),
    );
  }

  void _shareCard(BuildContext context) {
    // Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share functionality coming soon!')),
    );
  }

  void _viewQRCode(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRCodeViewScreen(profile: profile),
      ),
    );
  }
}

// Full card preview screen
class FullCardPreviewScreen extends StatelessWidget {
  final UserProfile profile;

  const FullCardPreviewScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('My Business Card'),
        actions: [_buildAppBarMenu(context)],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Hero(
            tag: 'user_business_card',
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return _getCardTemplate(constraints.maxWidth);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        switch (value) {
          case 'qr':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => QRCodeViewScreen(profile: profile),
              ),
            );
            break;
          case 'share':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share functionality coming soon!')),
            );
            break;
          case 'edit':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProfileScreen(profile: profile),
              ),
            );
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'qr',
          child: Row(
            children: [
              Icon(
                Icons.qr_code,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              const Text('QR Code'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'share',
          child: Row(
            children: [
              Icon(
                Icons.share,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              const Text('Share'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(
                Icons.edit,
                size: 20,
                color: Theme.of(context).colorScheme.tertiary,
              ),
              const SizedBox(width: 12),
              const Text('Edit Profile'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _getCardTemplate(double maxWidth) {
    final bool showQR = profile.showQROnCard && maxWidth >= 320;

    switch (profile.cardTheme) {
      case BusinessCardTheme.modern:
        return ModernBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.classic:
        return ClassicBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.minimal:
        return MinimalBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.gradient:
        return GradientBusinessCard(
          profile: profile,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.dark:
        return ModernBusinessCard(
          profile: profile,
          isDark: true,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
      case BusinessCardTheme.elegant:
        return ClassicBusinessCard(
          profile: profile,
          isElegant: true,
          showQR: showQR,
          customPrimaryColor: profile.customPrimaryColor,
          customAccentColor: profile.customAccentColor,
          layout: profile.cardLayout,
          showPhoto: profile.showPhotoOnCard,
          maxWidth: maxWidth,
        );
    }
  }
}

// QR Code full screen view
class QRCodeViewScreen extends StatelessWidget {
  final UserProfile profile;

  const QRCodeViewScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final qrSize = (screenWidth * 0.65).clamp(200.0, 300.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share QR code
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share QR code coming soon!')),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // QR Code container
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 24 : 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: QRCodeWidget(
                  profile: profile,
                  size: qrSize,
                  // Use custom colors if set
                  foregroundColor: profile.customPrimaryColor ?? Colors.black,
                ),
              ),

              SizedBox(height: isSmallScreen ? 24 : 32),

              // Name
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  profile.fullName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isSmallScreen ? 20 : 24,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Job Title
              if (profile.jobTitle != null) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    profile.jobTitle!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: isSmallScreen ? 14 : 16,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],

              // Company
              if (profile.company != null) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    profile.company!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: isSmallScreen ? 13 : 14,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],

              SizedBox(height: isSmallScreen ? 20 : 24),

              // Instruction
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 16 : 24,
                  vertical: isSmallScreen ? 10 : 12,
                ),
                decoration: BoxDecoration(
                  color:
                      profile.customPrimaryColor?.withOpacity(0.1) ??
                      Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.qr_code_scanner,
                      size: isSmallScreen ? 18 : 20,
                      color:
                          profile.customPrimaryColor ??
                          Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(width: isSmallScreen ? 6 : 8),
                    Flexible(
                      child: Text(
                        'Scan this QR code to save my contact',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                          fontSize: isSmallScreen ? 12 : 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable QR Code Widget
class QRCodeWidget extends StatelessWidget {
  final dynamic profile;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const QRCodeWidget({
    super.key,
    required this.profile,
    this.size = 200,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return QrImageView(
      data: _generateVCardData(),
      version: QrVersions.auto,
      size: size,
      backgroundColor: backgroundColor ?? Colors.white,
      foregroundColor: foregroundColor ?? Colors.black,
      errorCorrectionLevel: QrErrorCorrectLevel.H,
      padding: const EdgeInsets.all(0),
    );
  }

  String _generateVCardData() {
    final buffer = StringBuffer();

    buffer.writeln('BEGIN:VCARD');
    buffer.writeln('VERSION:3.0');

    // Name
    final lastName = profile.lastName ?? '';
    final firstName = profile.firstName ?? '';
    buffer.writeln('N:$lastName;$firstName;;;');
    buffer.writeln('FN:${profile.fullName}');

    // Organization and Title
    if (profile.company != null) {
      buffer.writeln('ORG:${profile.company}');
    }
    if (profile.jobTitle != null) {
      buffer.writeln('TITLE:${profile.jobTitle}');
    }

    // Phone
    if (profile.phone != null) {
      buffer.writeln('TEL;TYPE=CELL:${profile.phone}');
    }

    // Email
    if (profile.email != null) {
      buffer.writeln('EMAIL:${profile.email}');
    }

    // Website
    if (profile.website != null) {
      buffer.writeln('URL:${profile.website}');
    }

    // Address
    if (profile.address != null) {
      buffer.writeln('ADR:;;${profile.address};;;;');
    }

    buffer.writeln('END:VCARD');

    return buffer.toString();
  }
}
