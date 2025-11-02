import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../virtual_business_card.dart';

class ModernBusinessCard extends StatelessWidget {
  final UserProfile profile;
  final bool isDark;
  final bool showQR;
  final Color? customPrimaryColor;
  final Color? customAccentColor;
  final String layout;
  final bool showPhoto;
  final double? maxWidth;

  const ModernBusinessCard({
    super.key,
    required this.profile,
    this.isDark = false,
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

    // Determine if we're on a small device
    final isSmallDevice = screenWidth < 360;
    final isMediumDevice = screenWidth >= 360 && screenWidth < 600;

    final primaryColor =
        customPrimaryColor ??
        (isDark ? const Color(0xFF60A5FA) : theme.colorScheme.primary);
    final accentColor =
        customAccentColor ??
        (isDark ? const Color(0xFFFBBF24) : theme.colorScheme.secondary);

    final backgroundColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    switch (layout) {
      case 'compact':
        return _buildCompactLayout(
          primaryColor,
          accentColor,
          backgroundColor,
          textColor,
          isSmallDevice,
          isMediumDevice,
        );
      case 'detailed':
        return _buildDetailedLayout(
          primaryColor,
          accentColor,
          backgroundColor,
          textColor,
          isSmallDevice,
          isMediumDevice,
        );
      default:
        return _buildStandardLayout(
          primaryColor,
          accentColor,
          backgroundColor,
          textColor,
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
    bool isSmall,
    bool isMedium,
  ) {
    // Responsive dimensions
    final cardHeight = isSmall ? 160.0 : (isMedium ? 180.0 : 200.0);
    final borderRadius = isSmall ? 12.0 : 16.0;
    final padding = isSmall ? 12.0 : (isMedium ? 16.0 : 20.0);
    final qrSize = isSmall ? 60.0 : (isMedium ? 75.0 : 90.0);
    final qrPadding = isSmall ? 4.0 : 8.0;
    final photoSize = isSmall ? 35.0 : (isMedium ? 42.0 : 50.0);

    // Responsive font sizes
    final nameFontSize = isSmall ? 16.0 : (isMedium ? 18.0 : 20.0);
    final jobTitleFontSize = isSmall ? 10.0 : (isMedium ? 11.0 : 12.0);
    final companyFontSize = isSmall ? 9.0 : (isMedium ? 10.0 : 11.0);
    final contactFontSize = isSmall ? 8.0 : (isMedium ? 9.0 : 10.0);

    // Hide QR on very small devices if needed
    final shouldShowQR = showQR && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: primary.withOpacity(0.3),
          width: isSmall ? 1.5 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.2),
            blurRadius: isSmall ? 10 : 15,
            offset: Offset(0, isSmall ? 4 : 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(padding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left side - Profile info
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Photo if enabled
                          if (showPhoto && profile.photoPath != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                isSmall ? 6 : 8,
                              ),
                              child: Image.file(
                                File(profile.photoPath!),
                                width: photoSize,
                                height: photoSize,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(height: isSmall ? 6 : 12),
                          ],

                          // Name
                          Text(
                            profile.fullName,
                            style: TextStyle(
                              fontSize: nameFontSize,
                              fontWeight: FontWeight.bold,
                              color: text,
                            ),
                            maxLines: isSmall ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: isSmall ? 2 : 4),

                          // Job Title
                          if (profile.jobTitle != null)
                            Text(
                              profile.jobTitle!,
                              style: TextStyle(
                                fontSize: jobTitleFontSize,
                                color: primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                          // Company
                          if (profile.company != null)
                            Text(
                              profile.company!,
                              style: TextStyle(
                                fontSize: companyFontSize,
                                color: text.withOpacity(0.7),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),

                      // Contact info
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (profile.email != null)
                            _ContactInfo(
                              icon: Icons.email,
                              text: profile.email!,
                              color: text.withOpacity(0.8),
                              iconColor: accent,
                              fontSize: contactFontSize,
                              iconSize: isSmall ? 10 : 12,
                            ),
                          if (profile.phone != null)
                            _ContactInfo(
                              icon: Icons.phone,
                              text: profile.phone!,
                              color: text.withOpacity(0.8),
                              iconColor: accent,
                              fontSize: contactFontSize,
                              iconSize: isSmall ? 10 : 12,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Right side - QR Code
                if (shouldShowQR) ...[
                  SizedBox(width: isSmall ? 8 : 16),
                  Container(
                    width: qrSize,
                    height: qrSize,
                    padding: EdgeInsets.all(qrPadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isSmall ? 6 : 8),
                      border: Border.all(color: primary.withOpacity(0.2)),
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
          ),

          // Accent decoration (smaller on small devices)
          if (!isSmall)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: isMedium ? 70 : 100,
                height: isMedium ? 70 : 100,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [accent.withOpacity(0.2), accent.withOpacity(0)],
                  ),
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
    bool isSmall,
    bool isMedium,
  ) {
    final cardHeight = isSmall ? 120.0 : (isMedium ? 135.0 : 150.0);
    final borderRadius = isSmall ? 10.0 : 12.0;
    final padding = isSmall ? 10.0 : 16.0;
    final photoSize = isSmall ? 45.0 : 60.0;
    final qrSize = isSmall ? 50.0 : 70.0;

    final nameFontSize = isSmall ? 14.0 : (isMedium ? 16.0 : 18.0);
    final jobTitleFontSize = isSmall ? 9.0 : (isMedium ? 10.0 : 11.0);
    final emailFontSize = isSmall ? 8.0 : (isMedium ? 9.0 : 10.0);

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: primary.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.1),
            blurRadius: isSmall ? 6 : 10,
            offset: Offset(0, isSmall ? 2 : 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Row(
          children: [
            if (showPhoto && profile.photoPath != null && !isSmall) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(profile.photoPath!),
                  width: photoSize,
                  height: photoSize,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: isSmall ? 8 : 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    profile.fullName,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.bold,
                      color: text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (profile.jobTitle != null) ...[
                    SizedBox(height: isSmall ? 2 : 4),
                    Text(
                      profile.jobTitle!,
                      style: TextStyle(
                        fontSize: jobTitleFontSize,
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  SizedBox(height: isSmall ? 4 : 8),
                  if (profile.email != null)
                    Text(
                      profile.email!,
                      style: TextStyle(
                        fontSize: emailFontSize,
                        color: text.withOpacity(0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (showQR && !isSmall)
              Container(
                width: qrSize,
                height: qrSize,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: QRCodeWidget(
                  profile: profile,
                  size: qrSize - 8,
                  foregroundColor: primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedLayout(
    Color primary,
    Color accent,
    Color bg,
    Color text,
    bool isSmall,
    bool isMedium,
  ) {
    final cardHeight = isSmall ? 200.0 : (isMedium ? 225.0 : 250.0);
    final borderRadius = isSmall ? 12.0 : 16.0;
    final padding = isSmall ? 16.0 : 24.0;
    final photoSize = isSmall ? 50.0 : 70.0;
    final qrSize = isSmall ? 60.0 : 80.0;

    final nameFontSize = isSmall ? 18.0 : (isMedium ? 20.0 : 22.0);
    final jobTitleFontSize = isSmall ? 11.0 : (isMedium ? 12.0 : 13.0);
    final companyFontSize = isSmall ? 10.0 : (isMedium ? 11.0 : 12.0);
    final contactFontSize = isSmall ? 8.0 : (isMedium ? 9.0 : 10.0);

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: primary.withOpacity(0.3),
          width: isSmall ? 1.5 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.2),
            blurRadius: isSmall ? 12 : 20,
            offset: Offset(0, isSmall ? 6 : 10),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showPhoto && profile.photoPath != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(isSmall ? 8 : 12),
                    child: Image.file(
                      File(profile.photoPath!),
                      width: photoSize,
                      height: photoSize,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: isSmall ? 10 : 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        style: TextStyle(
                          fontSize: nameFontSize,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                        maxLines: isSmall ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (profile.jobTitle != null) ...[
                        SizedBox(height: isSmall ? 2 : 4),
                        Text(
                          profile.jobTitle!,
                          style: TextStyle(
                            fontSize: jobTitleFontSize,
                            color: primary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (profile.company != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          profile.company!,
                          style: TextStyle(
                            fontSize: companyFontSize,
                            color: text.withOpacity(0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (showQR && !isSmall)
                  Container(
                    width: qrSize,
                    height: qrSize,
                    padding: EdgeInsets.all(isSmall ? 4 : 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isSmall ? 6 : 8),
                      border: Border.all(color: primary.withOpacity(0.2)),
                    ),
                    child: QRCodeWidget(
                      profile: profile,
                      size: qrSize - (isSmall ? 8 : 12),
                      foregroundColor: primary,
                    ),
                  ),
              ],
            ),
            const Spacer(),
            // Contact details
            Wrap(
              spacing: isSmall ? 8 : 16,
              runSpacing: isSmall ? 4 : 8,
              children: [
                if (profile.email != null)
                  _ContactInfo(
                    icon: Icons.email,
                    text: profile.email!,
                    color: text.withOpacity(0.8),
                    iconColor: accent,
                    fontSize: contactFontSize,
                    iconSize: isSmall ? 10 : 12,
                  ),
                if (profile.phone != null)
                  _ContactInfo(
                    icon: Icons.phone,
                    text: profile.phone!,
                    color: text.withOpacity(0.8),
                    iconColor: accent,
                    fontSize: contactFontSize,
                    iconSize: isSmall ? 10 : 12,
                  ),
                if (profile.website != null && !isSmall)
                  _ContactInfo(
                    icon: Icons.language,
                    text: profile.website!,
                    color: text.withOpacity(0.8),
                    iconColor: accent,
                    fontSize: contactFontSize,
                    iconSize: isSmall ? 10 : 12,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color iconColor;
  final double fontSize;
  final double iconSize;

  const _ContactInfo({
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
            style: TextStyle(fontSize: fontSize, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
