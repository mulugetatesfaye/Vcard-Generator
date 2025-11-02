import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../virtual_business_card.dart';

class GradientBusinessCard extends StatelessWidget {
  final UserProfile profile;
  final bool showQR;
  final Color? customPrimaryColor;
  final Color? customAccentColor;
  final String layout;
  final bool showPhoto;
  final double? maxWidth;

  const GradientBusinessCard({
    super.key,
    required this.profile,
    this.showQR = true,
    this.customPrimaryColor,
    this.customAccentColor,
    this.layout = 'standard',
    this.showPhoto = true,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Determine device size
    final isSmallDevice = screenWidth < 360;
    final isMediumDevice = screenWidth >= 360 && screenWidth < 600;

    // Use custom colors or fallback to vibrant gradient colors
    final primaryColor =
        customPrimaryColor ?? const Color(0xFF6366F1); // Indigo
    final accentColor = customAccentColor ?? const Color(0xFFEC4899); // Pink

    switch (layout) {
      case 'compact':
        return _buildCompactLayout(
          primaryColor,
          accentColor,
          isSmallDevice,
          isMediumDevice,
        );
      case 'detailed':
        return _buildDetailedLayout(
          primaryColor,
          accentColor,
          isSmallDevice,
          isMediumDevice,
        );
      default:
        return _buildStandardLayout(
          primaryColor,
          accentColor,
          isSmallDevice,
          isMediumDevice,
        );
    }
  }

  Widget _buildStandardLayout(
    Color primary,
    Color accent,
    bool isSmall,
    bool isMedium,
  ) {
    // Responsive dimensions - more aggressive sizing
    final cardHeight = isSmall ? 140.0 : (isMedium ? 170.0 : 200.0);
    final borderRadius = isSmall ? 12.0 : (isMedium ? 16.0 : 20.0);
    final padding = isSmall ? 10.0 : (isMedium ? 16.0 : 20.0);
    final photoSize = isSmall ? 35.0 : (isMedium ? 45.0 : 55.0);
    final photoBorder = isSmall ? 1.5 : 2.5;
    final qrSize = isSmall ? 60.0 : (isMedium ? 70.0 : 85.0);
    final qrPadding = isSmall ? 4.0 : (isMedium ? 5.0 : 6.0);
    final qrBorderRadius = isSmall ? 6.0 : (isMedium ? 8.0 : 10.0);
    final glowLineWidth = isSmall ? 25.0 : (isMedium ? 35.0 : 45.0);
    final glowLineHeight = isSmall ? 1.5 : 2.5;

    // Decorative circle sizes
    final topCircleSize = isSmall ? 70.0 : (isMedium ? 90.0 : 110.0);

    // Responsive font sizes - more aggressive reduction
    final nameFontSize = isSmall ? 13.0 : (isMedium ? 17.0 : 20.0);
    final jobTitleFontSize = isSmall ? 8.5 : (isMedium ? 10.0 : 11.0);
    final companyFontSize = isSmall ? 7.5 : (isMedium ? 9.0 : 10.0);
    final contactFontSize = isSmall ? 7.0 : (isMedium ? 8.5 : 9.5);
    final contactIconSize = isSmall ? 9.0 : 11.0;

    final shouldShowQR = showQR && !isSmall;
    final shouldShowPhoto = showPhoto && profile.photoPath != null;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(isSmall ? 0.25 : 0.35),
            blurRadius: isSmall ? 12 : (isMedium ? 18 : 22),
            offset: Offset(0, isSmall ? 4 : 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            // Decorative circles (only on larger devices)
            if (isMedium || (!isSmall && !isMedium)) ...[
              Positioned(
                top: -25,
                right: -25,
                child: Container(
                  width: topCircleSize,
                  height: topCircleSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
            ],

            // Content
            Padding(
              padding: EdgeInsets.all(padding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left side - Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Photo
                        if (shouldShowPhoto && !isSmall) ...[
                          Container(
                            width: photoSize,
                            height: photoSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: photoBorder,
                              ),
                              image: DecorationImage(
                                image: FileImage(File(profile.photoPath!)),
                                fit: BoxFit.cover,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: isSmall ? 4 : 8,
                                  offset: Offset(0, isSmall ? 1 : 3),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isSmall ? 4 : 6),
                        ],

                        // Name
                        Text(
                          profile.fullName,
                          style: TextStyle(
                            fontSize: nameFontSize,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                            height: 1.1,
                            shadows: const [
                              Shadow(
                                color: Colors.black26,
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: isSmall ? 2 : 3),

                        // Glow line
                        Container(
                          width: glowLineWidth,
                          height: glowLineHeight,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.4),
                                blurRadius: isSmall ? 3 : 6,
                                spreadRadius: isSmall ? 0.5 : 1,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: isSmall ? 2 : 4),

                        // Job Title
                        if (profile.jobTitle != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 1),
                            child: Text(
                              profile.jobTitle!,
                              style: TextStyle(
                                fontSize: jobTitleFontSize,
                                color: Colors.white.withOpacity(0.95),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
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
                              color: Colors.white.withOpacity(0.85),
                              fontWeight: FontWeight.w400,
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
                            child: _GradientContact(
                              icon: Icons.email_outlined,
                              text: profile.email!,
                              fontSize: contactFontSize,
                              iconSize: contactIconSize,
                            ),
                          ),
                        if (profile.phone != null)
                          _GradientContact(
                            icon: Icons.phone_outlined,
                            text: profile.phone!,
                            fontSize: contactFontSize,
                            iconSize: contactIconSize,
                          ),
                      ],
                    ),
                  ),

                  // Right side - QR Code
                  if (shouldShowQR) ...[
                    SizedBox(width: isSmall ? 8 : 12),
                    Container(
                      width: qrSize,
                      height: qrSize,
                      padding: EdgeInsets.all(qrPadding),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(qrBorderRadius),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: isSmall ? 6 : 12,
                            offset: Offset(0, isSmall ? 2 : 4),
                          ),
                        ],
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
          ],
        ),
      ),
    );
  }

  Widget _buildCompactLayout(
    Color primary,
    Color accent,
    bool isSmall,
    bool isMedium,
  ) {
    final cardHeight = isSmall ? 110.0 : (isMedium ? 130.0 : 145.0);
    final borderRadius = isSmall ? 10.0 : (isMedium ? 12.0 : 14.0);
    final padding = isSmall ? 10.0 : (isMedium ? 14.0 : 16.0);
    final photoSize = isSmall ? 40.0 : 50.0;
    final photoBorder = isSmall ? 1.5 : 2.0;
    final qrSize = isSmall ? 50.0 : 65.0;
    final qrPadding = isSmall ? 3.0 : 5.0;
    final qrBorderRadius = isSmall ? 5.0 : 7.0;
    final glowLineWidth = isSmall ? 20.0 : 30.0;
    final glowLineHeight = isSmall ? 1.5 : 2.0;

    final nameFontSize = isSmall ? 12.0 : (isMedium ? 14.5 : 16.5);
    final jobTitleFontSize = isSmall ? 7.5 : (isMedium ? 8.5 : 9.5);
    final emailFontSize = isSmall ? 6.5 : (isMedium ? 7.5 : 8.5);

    final shouldShowQR = showQR && !isSmall;
    final shouldShowPhoto = showPhoto && profile.photoPath != null && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(isSmall ? 0.2 : 0.25),
            blurRadius: isSmall ? 8 : 12,
            offset: Offset(0, isSmall ? 2 : 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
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
                    border: Border.all(color: Colors.white, width: photoBorder),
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
                      profile.fullName,
                      style: TextStyle(
                        fontSize: nameFontSize,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isSmall ? 2 : 3),
                    Container(
                      width: glowLineWidth,
                      height: glowLineHeight,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    SizedBox(height: isSmall ? 3 : 5),
                    if (profile.jobTitle != null)
                      Text(
                        profile.jobTitle!,
                        style: TextStyle(
                          fontSize: jobTitleFontSize,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (profile.email != null) ...[
                      SizedBox(height: isSmall ? 2 : 3),
                      Text(
                        profile.email!,
                        style: TextStyle(
                          fontSize: emailFontSize,
                          color: Colors.white.withOpacity(0.8),
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              // QR
              if (shouldShowQR) ...[
                SizedBox(width: isSmall ? 6 : 8),
                Container(
                  width: qrSize,
                  height: qrSize,
                  padding: EdgeInsets.all(qrPadding),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(qrBorderRadius),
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
      ),
    );
  }

  Widget _buildDetailedLayout(
    Color primary,
    Color accent,
    bool isSmall,
    bool isMedium,
  ) {
    final cardHeight = isSmall ? 180.0 : (isMedium ? 215.0 : 245.0);
    final borderRadius = isSmall ? 14.0 : (isMedium ? 18.0 : 22.0);
    final padding = isSmall ? 14.0 : (isMedium ? 19.0 : 24.0);
    final photoSize = isSmall ? 50.0 : (isMedium ? 60.0 : 70.0);
    final photoBorder = isSmall ? 2.0 : 2.5;
    final qrSize = isSmall ? 65.0 : (isMedium ? 75.0 : 88.0);
    final qrPadding = isSmall ? 5.0 : (isMedium ? 7.0 : 9.0);
    final qrBorderRadius = isSmall ? 8.0 : (isMedium ? 10.0 : 12.0);
    final glowLineWidth = isSmall ? 35.0 : (isMedium ? 45.0 : 55.0);
    final glowLineHeight = isSmall ? 1.5 : 2.5;

    final nameFontSize = isSmall ? 16.0 : (isMedium ? 19.0 : 22.0);
    final jobTitleFontSize = isSmall ? 10.0 : (isMedium ? 11.0 : 12.0);
    final companyFontSize = isSmall ? 9.0 : (isMedium ? 10.0 : 11.0);
    final contactFontSize = isSmall ? 7.5 : (isMedium ? 8.5 : 9.5);
    final contactIconSize = isSmall ? 9.0 : 11.0;

    final shouldShowQR = showQR && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(isSmall ? 0.35 : 0.45),
            blurRadius: isSmall ? 16 : (isMedium ? 22 : 28),
            offset: Offset(0, isSmall ? 6 : (isMedium ? 10 : 13)),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            // Decorative circles (minimal on small)
            if (!isSmall) ...[
              Positioned(
                top: -35,
                right: -35,
                child: Container(
                  width: isMedium ? 110.0 : 140.0,
                  height: isMedium ? 110.0 : 140.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
            ],

            // Content
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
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
                              color: Colors.white,
                              width: photoBorder,
                            ),
                            image: DecorationImage(
                              image: FileImage(File(profile.photoPath!)),
                              fit: BoxFit.cover,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius: isSmall ? 8 : 12,
                                offset: Offset(0, isSmall ? 2 : 4),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: isSmall ? 10 : 16),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              profile.fullName,
                              style: TextStyle(
                                fontSize: nameFontSize,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.4,
                                height: 1.1,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 5,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: isSmall ? 3 : 6),
                            Container(
                              width: glowLineWidth,
                              height: glowLineHeight,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.5),
                                    blurRadius: isSmall ? 5 : 8,
                                    spreadRadius: 1.5,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: isSmall ? 3 : 6),
                            if (profile.jobTitle != null)
                              Text(
                                profile.jobTitle!,
                                style: TextStyle(
                                  fontSize: jobTitleFontSize,
                                  color: Colors.white.withOpacity(0.95),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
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
                                  color: Colors.white.withOpacity(0.85),
                                  fontWeight: FontWeight.w400,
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
                            borderRadius: BorderRadius.circular(qrBorderRadius),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: isSmall ? 10 : 16,
                                offset: Offset(0, isSmall ? 3 : 6),
                              ),
                            ],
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
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.5),
                          Colors.white.withOpacity(0),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: isSmall ? 8 : 12),

                  // Contact details
                  Wrap(
                    spacing: isSmall ? 10 : (isMedium ? 14 : 18),
                    runSpacing: isSmall ? 3 : 6,
                    children: [
                      if (profile.email != null)
                        _GradientContact(
                          icon: Icons.email_outlined,
                          text: profile.email!,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                      if (profile.phone != null)
                        _GradientContact(
                          icon: Icons.phone_outlined,
                          text: profile.phone!,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                      if (profile.website != null && !isSmall)
                        _GradientContact(
                          icon: Icons.language,
                          text: profile.website!,
                          fontSize: contactFontSize,
                          iconSize: contactIconSize,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientContact extends StatelessWidget {
  final IconData icon;
  final String text;
  final double fontSize;
  final double iconSize;

  const _GradientContact({
    required this.icon,
    required this.text,
    this.fontSize = 10,
    this.iconSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: Colors.white.withOpacity(0.9)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              color: Colors.white.withOpacity(0.85),
              letterSpacing: 0.2,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
