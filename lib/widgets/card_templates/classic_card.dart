import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../virtual_business_card.dart';

class ClassicBusinessCard extends StatelessWidget {
  final UserProfile profile;
  final bool isElegant;
  final bool showQR;
  final Color? customPrimaryColor;
  final Color? customAccentColor;
  final String layout;
  final bool showPhoto;
  final double? maxWidth;

  const ClassicBusinessCard({
    super.key,
    required this.profile,
    this.isElegant = false,
    this.showQR = true,
    this.customPrimaryColor,
    this.customAccentColor,
    this.layout = 'standard',
    this.showPhoto = true,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Determine device size
    final isSmallDevice = screenWidth < 360;
    final isMediumDevice = screenWidth >= 360 && screenWidth < 600;

    final primaryColor = customPrimaryColor ?? theme.colorScheme.primary;
    final accentColor =
        customAccentColor ??
        (isElegant ? const Color(0xFFD4AF37) : theme.colorScheme.secondary);

    final backgroundColor = isElegant ? const Color(0xFF1C1C1E) : Colors.white;
    final textColor = isElegant ? Colors.white : const Color(0xFF1A1A1A);
    final subtleColor = isElegant
        ? Colors.white.withOpacity(0.7)
        : Colors.black54;

    switch (layout) {
      case 'compact':
        return _buildCompactLayout(
          primaryColor,
          accentColor,
          backgroundColor,
          textColor,
          subtleColor,
          isSmallDevice,
          isMediumDevice,
        );
      case 'detailed':
        return _buildDetailedLayout(
          primaryColor,
          accentColor,
          backgroundColor,
          textColor,
          subtleColor,
          isSmallDevice,
          isMediumDevice,
        );
      default:
        return _buildStandardLayout(
          primaryColor,
          accentColor,
          backgroundColor,
          textColor,
          subtleColor,
          isSmallDevice,
          isMediumDevice,
        );
    }
  }

  Widget _buildStandardLayout(
    Color primary,
    Color accent,
    Color bg,
    Color text,
    Color subtle,
    bool isSmall,
    bool isMedium,
  ) {
    // Responsive dimensions - more aggressive
    final cardHeight = isSmall ? 140.0 : (isMedium ? 170.0 : 200.0);
    final topBarHeight = isSmall ? 5.0 : (isMedium ? 6.5 : 8.0);
    final padding = isSmall ? 10.0 : (isMedium ? 14.0 : 18.0);
    final photoSize = isSmall ? 32.0 : (isMedium ? 38.0 : 45.0);
    final qrSize = isSmall ? 55.0 : (isMedium ? 68.0 : 80.0);
    final qrPadding = isSmall ? 3.0 : (isMedium ? 4.5 : 6.0);
    final dividerWidth = isSmall ? 25.0 : (isMedium ? 32.0 : 38.0);

    // Responsive font sizes - more aggressive reduction
    final nameFontSize = isSmall ? 12.5 : (isMedium ? 15.0 : 17.0);
    final nameLetterSpacing = isSmall ? 0.3 : (isElegant ? 1.5 : 0.8);
    final jobTitleFontSize = isSmall ? 8.5 : (isMedium ? 10.0 : 11.0);
    final companyFontSize = isSmall ? 8.0 : (isMedium ? 9.0 : 10.0);
    final scanMeFontSize = isSmall ? 6.5 : 7.5;
    final contactFontSize = isSmall ? 7.0 : (isMedium ? 8.5 : 9.5);
    final contactIconSize = isSmall ? 9.0 : 11.0;

    final shouldShowQR = showQR && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isElegant ? accent.withOpacity(0.3) : primary.withOpacity(0.2),
          width: isElegant ? (isSmall ? 1.5 : 2) : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isElegant ? 0.3 : 0.1),
            blurRadius: isElegant ? (isSmall ? 10 : 18) : (isSmall ? 5 : 8),
            offset: Offset(0, isSmall ? 2 : 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top accent bar
          Container(
            height: topBarHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isElegant
                    ? [accent, accent.withOpacity(0.6)]
                    : [primary, primary.withOpacity(0.7)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left side - Profile info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Photo
                        if (showPhoto &&
                            profile.photoPath != null &&
                            !isSmall) ...[
                          Container(
                            width: photoSize,
                            height: photoSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accent.withOpacity(0.3),
                                width: isSmall ? 1.5 : 2,
                              ),
                              image: DecorationImage(
                                image: FileImage(File(profile.photoPath!)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(height: isSmall ? 4 : 8),
                        ],

                        // Name
                        Text(
                          profile.fullName.toUpperCase(),
                          style: TextStyle(
                            fontSize: nameFontSize,
                            fontWeight: FontWeight.w700,
                            color: text,
                            letterSpacing: nameLetterSpacing,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: isSmall ? 2 : 4),

                        // Divider
                        Container(
                          width: dividerWidth,
                          height: isSmall ? 1.5 : 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [accent, accent.withOpacity(0)],
                            ),
                          ),
                        ),

                        SizedBox(height: isSmall ? 2 : 4),

                        // Job Title
                        if (profile.jobTitle != null)
                          Padding(
                            padding: EdgeInsets.only(bottom: isSmall ? 1 : 2),
                            child: Text(
                              profile.jobTitle!,
                              style: TextStyle(
                                fontSize: jobTitleFontSize,
                                color: primary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                        // Company
                        if (profile.company != null)
                          Text(
                            profile.company!,
                            style: TextStyle(
                              fontSize: companyFontSize,
                              color: subtle,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                        SizedBox(height: isSmall ? 6 : 10),

                        // Contact info
                        if (profile.email != null)
                          Padding(
                            padding: EdgeInsets.only(bottom: isSmall ? 1 : 2),
                            child: _ContactRow(
                              icon: Icons.email_outlined,
                              text: profile.email!,
                              color: subtle,
                              iconColor: accent,
                              fontSize: contactFontSize,
                              iconSize: contactIconSize,
                            ),
                          ),
                        if (profile.phone != null)
                          _ContactRow(
                            icon: Icons.phone_outlined,
                            text: profile.phone!,
                            color: subtle,
                            iconColor: accent,
                            fontSize: contactFontSize,
                            iconSize: contactIconSize,
                          ),
                      ],
                    ),
                  ),

                  // Right side - QR Code
                  if (shouldShowQR) ...[
                    SizedBox(width: isSmall ? 6 : 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: qrSize,
                          height: qrSize,
                          padding: EdgeInsets.all(qrPadding),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: accent.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: QRCodeWidget(
                            profile: profile,
                            size: qrSize - (qrPadding * 2),
                            foregroundColor: primary,
                          ),
                        ),
                        if (!isSmall) ...[
                          SizedBox(height: isSmall ? 2 : 3),
                          Text(
                            'SCAN ME',
                            style: TextStyle(
                              fontSize: scanMeFontSize,
                              color: accent,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout(
    Color primary,
    Color accent,
    Color bg,
    Color text,
    Color subtle,
    bool isSmall,
    bool isMedium,
  ) {
    final cardHeight = isSmall ? 110.0 : (isMedium ? 128.0 : 145.0);
    final topBarHeight = isSmall ? 3.5 : (isMedium ? 4.5 : 6.0);
    final padding = isSmall ? 8.0 : (isMedium ? 11.0 : 14.0);
    final photoSize = isSmall ? 38.0 : 48.0;
    final qrSize = isSmall ? 48.0 : 58.0;

    final nameFontSize = isSmall ? 11.5 : (isMedium ? 13.5 : 15.0);
    final nameLetterSpacing = isSmall ? 0.4 : 0.8;
    final jobTitleFontSize = isSmall ? 7.5 : (isMedium ? 8.5 : 9.5);
    final emailFontSize = isSmall ? 6.5 : (isMedium ? 7.5 : 8.5);

    final shouldShowQR = showQR && !isSmall;
    final shouldShowPhoto = showPhoto && profile.photoPath != null && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isElegant ? accent.withOpacity(0.3) : primary.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: isSmall ? 3 : 6,
            offset: Offset(0, isSmall ? 1 : 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top bar
          Container(
            height: topBarHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withOpacity(0.6)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Photo
                  if (shouldShowPhoto) ...[
                    Container(
                      width: photoSize,
                      height: photoSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withOpacity(0.3),
                          width: isSmall ? 1 : 1.5,
                        ),
                        image: DecorationImage(
                          image: FileImage(File(profile.photoPath!)),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: isSmall ? 6 : 10),
                  ],

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          profile.fullName.toUpperCase(),
                          style: TextStyle(
                            fontSize: nameFontSize,
                            fontWeight: FontWeight.w700,
                            color: text,
                            letterSpacing: nameLetterSpacing,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: isSmall ? 2 : 3),
                        if (profile.jobTitle != null)
                          Text(
                            profile.jobTitle!,
                            style: TextStyle(
                              fontSize: jobTitleFontSize,
                              color: primary,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        SizedBox(height: isSmall ? 3 : 5),
                        if (profile.email != null)
                          Text(
                            profile.email!,
                            style: TextStyle(
                              fontSize: emailFontSize,
                              color: subtle,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),

                  // QR
                  if (shouldShowQR) ...[
                    SizedBox(width: isSmall ? 5 : 8),
                    Container(
                      width: qrSize,
                      height: qrSize,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: accent.withOpacity(0.3)),
                      ),
                      child: QRCodeWidget(
                        profile: profile,
                        size: qrSize - 6,
                        foregroundColor: primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedLayout(
    Color primary,
    Color accent,
    Color bg,
    Color text,
    Color subtle,
    bool isSmall,
    bool isMedium,
  ) {
    final cardHeight = isSmall ? 180.0 : (isMedium ? 215.0 : 245.0);
    final topBarHeight = isSmall ? 6.0 : (isMedium ? 7.5 : 9.0);
    final padding = isSmall ? 14.0 : (isMedium ? 18.0 : 22.0);
    final photoSize = isSmall ? 48.0 : (isMedium ? 58.0 : 68.0);
    final qrSize = isSmall ? 62.0 : (isMedium ? 74.0 : 86.0);
    final qrPadding = isSmall ? 4.5 : (isMedium ? 5.5 : 7.0);
    final dividerWidth = isSmall ? 35.0 : (isMedium ? 45.0 : 55.0);

    final nameFontSize = isSmall ? 15.0 : (isMedium ? 18.0 : 21.0);
    final nameLetterSpacing = isSmall ? 0.8 : 1.6;
    final jobTitleFontSize = isSmall ? 10.0 : (isMedium ? 11.0 : 12.0);
    final companyFontSize = isSmall ? 9.0 : (isMedium ? 10.0 : 11.0);
    final contactFontSize = isSmall ? 7.5 : (isMedium ? 8.5 : 9.5);
    final contactIconSize = isSmall ? 9.0 : 11.0;

    final shouldShowQR = showQR && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isElegant ? accent.withOpacity(0.3) : primary.withOpacity(0.2),
          width: isSmall ? 1.5 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isElegant ? 0.35 : 0.12),
            blurRadius: isSmall ? 12 : (isMedium ? 18 : 22),
            offset: Offset(0, isSmall ? 3 : (isMedium ? 5 : 7)),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top accent bar
          Container(
            height: topBarHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withOpacity(0.6)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with photo and name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showPhoto && profile.photoPath != null) ...[
                        Container(
                          width: photoSize,
                          height: photoSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: accent.withOpacity(0.5),
                              width: isSmall ? 2 : 2.5,
                            ),
                            image: DecorationImage(
                              image: FileImage(File(profile.photoPath!)),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(width: isSmall ? 8 : 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              profile.fullName.toUpperCase(),
                              style: TextStyle(
                                fontSize: nameFontSize,
                                fontWeight: FontWeight.w700,
                                color: text,
                                letterSpacing: nameLetterSpacing,
                                height: 1.1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: isSmall ? 3 : 6),
                            Container(
                              width: dividerWidth,
                              height: isSmall ? 1.5 : 2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [accent, accent.withOpacity(0)],
                                ),
                              ),
                            ),
                            SizedBox(height: isSmall ? 3 : 6),
                            if (profile.jobTitle != null)
                              Text(
                                profile.jobTitle!,
                                style: TextStyle(
                                  fontSize: jobTitleFontSize,
                                  color: primary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (profile.company != null)
                              Text(
                                profile.company!,
                                style: TextStyle(
                                  fontSize: companyFontSize,
                                  color: subtle,
                                  fontWeight: FontWeight.w500,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      if (shouldShowQR) ...[
                        SizedBox(width: isSmall ? 6 : 10),
                        Container(
                          width: qrSize,
                          height: qrSize,
                          padding: EdgeInsets.all(qrPadding),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: accent.withOpacity(0.3),
                              width: isSmall ? 1 : 1.5,
                            ),
                          ),
                          child: QRCodeWidget(
                            profile: profile,
                            size: qrSize - (qrPadding * 2),
                            foregroundColor: primary,
                          ),
                        ),
                      ],
                    ],
                  ),

                  SizedBox(height: isSmall ? 10 : 16),

                  // Divider
                  Container(height: 1, color: accent.withOpacity(0.2)),

                  SizedBox(height: isSmall ? 8 : 12),

                  // Contact details
                  Wrap(
                    spacing: isSmall ? 10 : (isMedium ? 14 : 18),
                    runSpacing: isSmall ? 3 : 6,
                    children: [
                      if (profile.email != null)
                        _ContactRow(
                          icon: Icons.email_outlined,
                          text: profile.email!,
                          color: subtle,
                          iconColor: accent,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                      if (profile.phone != null)
                        _ContactRow(
                          icon: Icons.phone_outlined,
                          text: profile.phone!,
                          color: subtle,
                          iconColor: accent,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                      if (profile.website != null && !isSmall)
                        _ContactRow(
                          icon: Icons.language,
                          text: profile.website!,
                          color: subtle,
                          iconColor: accent,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                      if (profile.address != null && !isSmall && isMedium)
                        _ContactRow(
                          icon: Icons.location_on_outlined,
                          text: profile.address!,
                          color: subtle,
                          iconColor: accent,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color iconColor;
  final double fontSize;
  final double iconSize;

  const _ContactRow({
    required this.icon,
    required this.text,
    required this.color,
    required this.iconColor,
    this.fontSize = 10,
    this.iconSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: iconColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: fontSize, color: color, height: 1.2),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
