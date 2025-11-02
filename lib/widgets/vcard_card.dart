import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/vcard_model.dart';
import 'dart:io';

/// Clean list-style vCard widget with dividers
class VCardCard extends StatelessWidget {
  final VCard vcard;
  final VoidCallback? onTap;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;
  final bool showDivider;

  const VCardCard({
    super.key,
    required this.vcard,
    this.onTap,
    this.onShare,
    this.onDelete,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 16 : 20,
                vertical: isSmallScreen ? 12 : 14,
              ),
              child: Row(
                children: [
                  // Avatar/Photo
                  _buildAvatar(context, isSmallScreen),

                  SizedBox(width: isSmallScreen ? 12 : 16),

                  // Info
                  Expanded(child: _buildInfo(context, isSmallScreen)),

                  // Category Badge
                  _buildCategoryBadge(context, isSmallScreen),

                  SizedBox(width: isSmallScreen ? 8 : 12),

                  // Action Button
                  _buildActionButton(context, isSmallScreen),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsets.only(
              left: isSmallScreen ? 76 : 88, // Align with text
            ),
            child: Divider(
              height: 1,
              thickness: 1,
              color: colorScheme.outlineVariant.withOpacity(0.3),
            ),
          ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildAvatar(BuildContext context, bool isSmallScreen) {
    final size = isSmallScreen ? 48.0 : 56.0;
    final fontSize = isSmallScreen ? 20.0 : 22.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: vcard.category.color.withOpacity(0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: vcard.category.color.withOpacity(0.2),
          width: 2,
        ),
      ),
      child: vcard.photoPath != null && File(vcard.photoPath!).existsSync()
          ? ClipOval(
              child: Image.file(
                File(vcard.photoPath!),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildInitials(fontSize);
                },
              ),
            )
          : _buildInitials(fontSize),
    );
  }

  Widget _buildInitials(double fontSize) {
    final initials = vcard.firstName.isNotEmpty
        ? '${vcard.firstName[0]}${vcard.lastName.isNotEmpty ? vcard.lastName[0] : ''}'
        : '?';

    return Center(
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          color: vcard.category.color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context, bool isSmallScreen) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name
        Text(
          vcard.fullName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: isSmallScreen ? 14 : 15,
            height: 1.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Organization/Title
        if (vcard.organization != null || vcard.title != null) ...[
          SizedBox(height: isSmallScreen ? 3 : 4),
          Text(
            _buildSubtitle(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: isSmallScreen ? 12 : 13,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        // Contact info (phone or email)
        if (vcard.phoneNumber != null || vcard.email != null) ...[
          SizedBox(height: isSmallScreen ? 3 : 4),
          _buildContactInfo(context, isSmallScreen),
        ],
      ],
    );
  }

  String _buildSubtitle() {
    if (vcard.title != null && vcard.organization != null) {
      return '${vcard.title} at ${vcard.organization}';
    } else if (vcard.title != null) {
      return vcard.title!;
    } else if (vcard.organization != null) {
      return vcard.organization!;
    }
    return '';
  }

  Widget _buildContactInfo(BuildContext context, bool isSmallScreen) {
    final colorScheme = Theme.of(context).colorScheme;
    final fontSize = isSmallScreen ? 11.0 : 12.0;

    // Prioritize phone, then email
    final displayText = vcard.phoneNumber ?? vcard.email ?? '';
    final icon = vcard.phoneNumber != null ? Icons.phone : Icons.email;

    return Row(
      children: [
        Icon(
          icon,
          size: isSmallScreen ? 12 : 13,
          color: colorScheme.primary.withOpacity(0.7),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            displayText,
            style: TextStyle(
              fontSize: fontSize,
              color: colorScheme.onSurfaceVariant.withOpacity(0.8),
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBadge(BuildContext context, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 6 : 8,
        vertical: isSmallScreen ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: vcard.category.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        vcard.category.icon,
        size: isSmallScreen ? 14 : 16,
        color: vcard.category.color,
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, bool isSmallScreen) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        color: colorScheme.onSurfaceVariant.withOpacity(0.6),
        size: isSmallScreen ? 20 : 22,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: EdgeInsets.zero,
      splashRadius: 20,
      onSelected: (value) {
        switch (value) {
          case 'share':
            onShare?.call();
            break;
          case 'delete':
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'share',
          height: isSmallScreen ? 40 : 44,
          child: Row(
            children: [
              Icon(Icons.share_outlined, size: 20, color: colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                'Share',
                style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          height: isSmallScreen ? 40 : 44,
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 20, color: colorScheme.error),
              const SizedBox(width: 12),
              Text(
                'Delete',
                style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
