import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../virtual_business_card.dart';

class MinimalBusinessCard extends StatelessWidget {
  final UserProfile profile;
  final bool showQR;
  final Color? customPrimaryColor;
  final Color? customAccentColor;
  final String layout;
  final bool showPhoto;
  final double? maxWidth;

  const MinimalBusinessCard({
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
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Determine device size
    final isSmallDevice = screenWidth < 360;
    final isMediumDevice = screenWidth >= 360 && screenWidth < 600;

    // Use custom colors or fallback to minimal colors
    final primaryColor =
        customPrimaryColor ?? const Color(0xFF2C2C2C); // Dark gray
    final accentColor =
        customAccentColor ?? const Color(0xFF6B6B6B); // Medium gray

    const backgroundColor = Colors.white;
    const textColor = Color(0xFF1A1A1A);
    const subtleColor = Color(0xFF757575);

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
    // Responsive dimensions
    final cardHeight = isSmall ? 160.0 : (isMedium ? 180.0 : 200.0);
    final padding = isSmall ? 16.0 : (isMedium ? 20.0 : 24.0);
    final photoSize = isSmall ? 60.0 : (isMedium ? 70.0 : 80.0);
    final qrSize = isSmall ? 65.0 : (isMedium ? 75.0 : 85.0);
    final qrPadding = isSmall ? 4.0 : (isMedium ? 5.0 : 6.0);
    final lineWidth = isSmall ? 20.0 : (isMedium ? 25.0 : 30.0);

    // Responsive font sizes
    final nameFontSize = isSmall ? 18.0 : (isMedium ? 21.0 : 24.0);
    final jobTitleFontSize = isSmall ? 9.0 : (isMedium ? 10.0 : 11.0);
    final companyFontSize = isSmall ? 8.0 : (isMedium ? 9.0 : 10.0);
    final contactFontSize = isSmall ? 7.0 : (isMedium ? 8.0 : 9.0);
    final letterSpacing = isSmall ? 0.3 : 0.5;
    final jobLetterSpacing = isSmall ? 0.6 : 1.0;

    final shouldShowQR = showQR && !isSmall;
    final shouldShowPhoto = showPhoto && profile.photoPath != null;
    final photoSpacing = isSmall ? 16.0 : 24.0;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(0), // Sharp corners for minimal
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: isSmall ? 6 : 10,
            offset: Offset(0, isSmall ? 1 : 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left side - Photo (if enabled)
            if (shouldShowPhoto) ...[
              Container(
                width: photoSize,
                height: photoSize,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  image: DecorationImage(
                    image: FileImage(File(profile.photoPath!)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: photoSpacing),
            ],

            // Middle - Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Name
                  Text(
                    profile.fullName,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w300,
                      color: text,
                      letterSpacing: letterSpacing,
                      height: 1.2,
                    ),
                    maxLines: isSmall ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: isSmall ? 3 : 4),

                  // Thin line
                  Container(width: lineWidth, height: 1, color: primary),

                  SizedBox(height: isSmall ? 6 : 8),

                  // Job Title
                  if (profile.jobTitle != null)
                    Text(
                      profile.jobTitle!,
                      style: TextStyle(
                        fontSize: jobTitleFontSize,
                        color: primary,
                        fontWeight: FontWeight.w400,
                        letterSpacing: jobLetterSpacing,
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
                        color: subtle,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  SizedBox(height: isSmall ? 8 : 12),

                  // Contact info (minimal style)
                  if (profile.email != null)
                    Text(
                      profile.email!,
                      style: TextStyle(
                        fontSize: contactFontSize,
                        color: subtle,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (profile.phone != null)
                    Text(
                      profile.phone!,
                      style: TextStyle(
                        fontSize: contactFontSize,
                        color: subtle,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),

            // Right side - QR Code
            if (shouldShowQR) ...[
              SizedBox(width: isSmall ? 10 : 16),
              Container(
                width: qrSize,
                height: qrSize,
                padding: EdgeInsets.all(qrPadding),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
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
    final cardHeight = isSmall ? 120.0 : (isMedium ? 135.0 : 150.0);
    final padding = isSmall ? 14.0 : (isMedium ? 17.0 : 20.0);
    final photoSize = isSmall ? 50.0 : 60.0;
    final qrSize = isSmall ? 55.0 : 70.0;
    final qrPadding = isSmall ? 3.0 : 4.0;
    final lineWidth = isSmall ? 18.0 : 25.0;

    final nameFontSize = isSmall ? 14.0 : (isMedium ? 16.0 : 18.0);
    final jobTitleFontSize = isSmall ? 7.0 : (isMedium ? 8.0 : 9.0);
    final emailFontSize = isSmall ? 6.5 : (isMedium ? 7.0 : 8.0);
    final letterSpacing = isSmall ? 0.2 : 0.3;
    final jobLetterSpacing = isSmall ? 0.5 : 0.8;

    final shouldShowQR = showQR && !isSmall;
    final shouldShowPhoto = showPhoto && profile.photoPath != null && !isSmall;
    final photoSpacing = isSmall ? 10.0 : 16.0;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: isSmall ? 4 : 8,
            offset: Offset(0, isSmall ? 1 : 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Row(
          children: [
            // Photo
            if (shouldShowPhoto) ...[
              Container(
                width: photoSize,
                height: photoSize,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  image: DecorationImage(
                    image: FileImage(File(profile.photoPath!)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: photoSpacing),
            ],

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    profile.fullName,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w300,
                      color: text,
                      letterSpacing: letterSpacing,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isSmall ? 1 : 2),
                  Container(width: lineWidth, height: 1, color: primary),
                  SizedBox(height: isSmall ? 4 : 6),
                  if (profile.jobTitle != null)
                    Text(
                      profile.jobTitle!,
                      style: TextStyle(
                        fontSize: jobTitleFontSize,
                        color: primary,
                        letterSpacing: jobLetterSpacing,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  SizedBox(height: isSmall ? 2 : 4),
                  if (profile.email != null)
                    Text(
                      profile.email!,
                      style: TextStyle(fontSize: emailFontSize, color: subtle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),

            // QR
            if (shouldShowQR) ...[
              SizedBox(width: isSmall ? 8 : 10),
              Container(
                width: qrSize,
                height: qrSize,
                padding: EdgeInsets.all(qrPadding),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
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
    final cardHeight = isSmall ? 200.0 : (isMedium ? 225.0 : 250.0);
    final padding = isSmall ? 16.0 : (isMedium ? 20.0 : 24.0);
    final photoSize = isSmall ? 70.0 : (isMedium ? 80.0 : 90.0);
    final qrSize = isSmall ? 70.0 : (isMedium ? 80.0 : 90.0);
    final qrPadding = isSmall ? 4.0 : (isMedium ? 5.0 : 6.0);
    final lineWidth = isSmall ? 30.0 : (isMedium ? 35.0 : 40.0);
    final photoSpacing = isSmall ? 16.0 : 24.0;

    final nameFontSize = isSmall ? 20.0 : (isMedium ? 23.0 : 26.0);
    final jobTitleFontSize = isSmall ? 10.0 : (isMedium ? 11.0 : 12.0);
    final companyFontSize = isSmall ? 9.0 : (isMedium ? 10.0 : 11.0);
    final labelFontSize = isSmall ? 7.0 : 8.0;
    final valueFontSize = isSmall ? 8.0 : (isMedium ? 9.0 : 10.0);
    final letterSpacing = isSmall ? 0.3 : 0.5;
    final jobLetterSpacing = isSmall ? 0.8 : 1.2;
    final labelLetterSpacing = isSmall ? 1.2 : 1.5;

    final shouldShowQR = showQR && !isSmall;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: isSmall ? 10 : 15,
            offset: Offset(0, isSmall ? 2 : 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section with photo and name
          Container(
            padding: EdgeInsets.all(padding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showPhoto && profile.photoPath != null) ...[
                  Container(
                    width: photoSize,
                    height: photoSize,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      image: DecorationImage(
                        image: FileImage(File(profile.photoPath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: photoSpacing),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        style: TextStyle(
                          fontSize: nameFontSize,
                          fontWeight: FontWeight.w300,
                          color: text,
                          letterSpacing: letterSpacing,
                          height: 1.2,
                        ),
                        maxLines: isSmall ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isSmall ? 4 : 6),
                      Container(width: lineWidth, height: 1, color: primary),
                      SizedBox(height: isSmall ? 6 : 10),
                      if (profile.jobTitle != null)
                        Text(
                          profile.jobTitle!,
                          style: TextStyle(
                            fontSize: jobTitleFontSize,
                            color: primary,
                            fontWeight: FontWeight.w400,
                            letterSpacing: jobLetterSpacing,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (profile.company != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          profile.company!,
                          style: TextStyle(
                            fontSize: companyFontSize,
                            color: subtle,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (shouldShowQR) ...[
                  SizedBox(width: isSmall ? 10 : 12),
                  Container(
                    width: qrSize,
                    height: qrSize,
                    padding: EdgeInsets.all(qrPadding),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE0E0E0)),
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

          // Divider
          Container(
            height: 1,
            color: const Color(0xFFE0E0E0),
            margin: EdgeInsets.symmetric(horizontal: padding),
          ),

          // Bottom section - Contact details
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (profile.email != null)
                    _MinimalContact(
                      label: 'EMAIL',
                      value: profile.email!,
                      primary: primary,
                      labelFontSize: labelFontSize,
                      valueFontSize: valueFontSize,
                      labelLetterSpacing: labelLetterSpacing,
                    ),
                  if (profile.phone != null) ...[
                    SizedBox(height: isSmall ? 6 : 8),
                    _MinimalContact(
                      label: 'PHONE',
                      value: profile.phone!,
                      primary: primary,
                      labelFontSize: labelFontSize,
                      valueFontSize: valueFontSize,
                      labelLetterSpacing: labelLetterSpacing,
                    ),
                  ],
                  if (profile.website != null && !isSmall) ...[
                    SizedBox(height: isSmall ? 6 : 8),
                    _MinimalContact(
                      label: 'WEB',
                      value: profile.website!,
                      primary: primary,
                      labelFontSize: labelFontSize,
                      valueFontSize: valueFontSize,
                      labelLetterSpacing: labelLetterSpacing,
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
}

class _MinimalContact extends StatelessWidget {
  final String label;
  final String value;
  final Color primary;
  final double labelFontSize;
  final double valueFontSize;
  final double labelLetterSpacing;

  const _MinimalContact({
    required this.label,
    required this.value,
    required this.primary,
    this.labelFontSize = 8,
    this.valueFontSize = 10,
    this.labelLetterSpacing = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: labelFontSize,
            color: primary,
            fontWeight: FontWeight.w600,
            letterSpacing: labelLetterSpacing,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize,
            color: const Color(0xFF757575),
            letterSpacing: 0.3,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
