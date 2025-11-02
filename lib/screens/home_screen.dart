import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vcard_generator/widgets/nfc_receive_screen.dart';
import '../services/vcard_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/vcard_card.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/virtual_business_card.dart';
import 'create_vcard_screen.dart';
import 'preview_screen.dart';
import 'card_scanner_screen.dart';
import 'all_contacts_screen.dart';

/// Home screen displaying list of saved vCards
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _recentContactsLimit = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VCardService>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          'SnapCard',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: Theme.of(context).colorScheme.primary,
            fontFamily: 'SF Pro Display',
          ),
        ),
        actions: [
          // Contact count badge
          Consumer<VCardService>(
            builder: (context, service, _) {
              if (!service.hasVCards) return const SizedBox.shrink();

              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${service.vcards.length}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Settings menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Menu',
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 50),
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 12),
                    const Text('My Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 12),
                    const Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'about',
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 12),
                    const Text('About'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer2<VCardService, UserProfileService>(
        builder: (context, vcardService, profileService, child) {
          if (vcardService.isLoading || profileService.profile == null) {
            return const LoadingIndicator(message: 'Loading...');
          }

          if (vcardService.error != null) {
            return _ErrorView(
              message: vcardService.error!,
              onRetry: () => vcardService.loadVCards(),
            );
          }

          return _buildContent(context, vcardService, profileService);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showActionSheet(context),
        child: const Icon(Icons.add),
      ).animate().scale(delay: 200.ms, duration: 400.ms),
    );
  }

  Widget _buildContent(
    BuildContext context,
    VCardService vcardService,
    UserProfileService profileService,
  ) {
    final profile = profileService.profile!;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;

    if (!vcardService.hasVCards) {
      // FIXED: Use CustomScrollView for proper overflow handling
      return CustomScrollView(
        slivers: [
          // Business Card as sliver
          SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: screenHeight * 0.4, // Max 40% of screen height
                minHeight: 150,
              ),
              child: VirtualBusinessCard(
                profile: profile,
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),
            ),
          ),

          // Empty state
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyView(
              onCreatePressed: () => _navigateToCreate(context),
              onScanPressed: () => _navigateToScanner(context),
            ),
          ),
        ],
      );
    }

    // Get recent contacts (limited)
    final allVCards = vcardService.vcards;
    final recentVCards = allVCards.take(_recentContactsLimit).toList();
    final hasMoreContacts = allVCards.length > _recentContactsLimit;

    // FIXED: Use CustomScrollView for better scroll behavior
    return CustomScrollView(
      slivers: [
        // Business Card as sliver (constrained)
        SliverToBoxAdapter(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.35, // Max 35% of screen height
              minHeight: 150,
            ),
            child: VirtualBusinessCard(
              profile: profile,
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),
          ),
        ),

        // Recent Contacts Header
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isSmallScreen ? 16 : 20,
              isSmallScreen ? 12 : 16,
              isSmallScreen ? 16 : 20,
              isSmallScreen ? 8 : 12,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: isSmallScreen ? 20 : 22,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(width: isSmallScreen ? 8 : 10),
                Text(
                  'Recent Contacts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (hasMoreContacts)
                  TextButton.icon(
                    onPressed: () => _navigateToAllContacts(context),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: Text(
                      'See All',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 8 : 12,
                        vertical: isSmallScreen ? 4 : 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1, end: 0),
        ),

        // Recent contacts list
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final vcard = recentVCards[index];
            return VCardCard(
              vcard: vcard,
              onTap: () => _navigateToPreview(context, vcard.id),
              onShare: () => _shareVCard(context, vcard.id),
              onDelete: () => _confirmDelete(context, vcard.id),
            );
          }, childCount: recentVCards.length),
        ),

        // Bottom padding
        SliverPadding(
          padding: EdgeInsets.only(bottom: isSmallScreen ? 80 : 100),
        ),
      ],
    );
  }

  // UPDATED: Added NFC receive callback
  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _ActionBottomSheet(
        onCreateTap: () {
          Navigator.pop(context);
          _navigateToCreate(context);
        },
        onScanTap: () {
          Navigator.pop(context);
          _navigateToScanner(context);
        },
        onNFCReceiveTap: () {
          // NEW: NFC Receive callback
          Navigator.pop(context);
          _navigateToNFCReceive(context);
        },
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String value) {
    switch (value) {
      case 'profile':
        _navigateToProfile(context);
        break;
      case 'settings':
        _navigateToSettings(context);
        break;
      case 'about':
        _showAboutDialog(context);
        break;
    }
  }

  void _navigateToProfile(BuildContext context) {
    // Navigate to profile screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile screen - Coming soon')),
    );
  }

  void _navigateToSettings(BuildContext context) {
    // Navigate to settings screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings screen - Coming soon')),
    );
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateVCardScreen()),
    );
  }

  void _navigateToScanner(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CardScannerScreen()),
    );
  }

  // NEW: Navigate to NFC Receive screen
  void _navigateToNFCReceive(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NFCReceiveScreen()),
    );
  }

  void _navigateToPreview(BuildContext context, String vcardId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PreviewScreen(vcardId: vcardId)),
    );
  }

  void _navigateToAllContacts(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AllContactsScreen()),
    );
  }

  Future<void> _shareVCard(BuildContext context, String vcardId) async {
    final vcardService = context.read<VCardService>();
    final vcard = vcardService.getVCardById(vcardId);

    if (vcard == null) return;

    try {
      await vcardService.shareVCard(vcard);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share vCard: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, String vcardId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete vCard'),
        content: const Text(
          'Are you sure you want to delete this vCard? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('vCard deleted successfully')),
          );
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

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SnapCard',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.contact_page, size: 48),
      children: [
        const Text(
          'Create, scan, and share digital business cards with QR codes.',
        ),
      ],
    );
  }
}

/// View All Contacts Card
class _ViewAllContactsCard extends StatelessWidget {
  final int totalContacts;
  final VoidCallback onTap;
  final bool isSmallScreen;

  const _ViewAllContactsCard({
    required this.totalContacts,
    required this.onTap,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12 : 16,
        vertical: isSmallScreen ? 6 : 8,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primaryContainer,
                  colorScheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.grid_view_rounded,
                    color: colorScheme.primary,
                    size: isSmallScreen ? 24 : 28,
                  ),
                ),
                SizedBox(width: isSmallScreen ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'View All Contacts',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Browse all $totalContacts contacts with filters',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer.withOpacity(
                            0.7,
                          ),
                          fontSize: isSmallScreen ? 11 : 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: colorScheme.primary,
                  size: isSmallScreen ? 18 : 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern Action Bottom Sheet
class _ActionBottomSheet extends StatelessWidget {
  final VoidCallback onCreateTap;
  final VoidCallback onScanTap;
  final VoidCallback onNFCReceiveTap;

  const _ActionBottomSheet({
    required this.onCreateTap,
    required this.onScanTap,
    required this.onNFCReceiveTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.add_circle,
                      color: colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New Contact',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Choose how to add',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            _ActionTile(
              icon: Icons.edit_outlined,
              title: 'Create Manually',
              subtitle: 'Fill in contact details yourself',
              color: colorScheme.primary,
              onTap: onCreateTap,
            ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.1, end: 0),

            _ActionTile(
              icon: Icons.document_scanner_outlined,
              title: 'Scan Business Card',
              subtitle: 'Use camera to scan a card',
              color: colorScheme.tertiary,
              onTap: onScanTap,
            ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1, end: 0),

            _ActionTile(
              icon: Icons.nfc,
              title: 'Receive via NFC',
              subtitle: 'Tap phones to receive contact',
              color: colorScheme.secondary,
              onTap: onNFCReceiveTap,
            ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1, end: 0),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.2), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: color, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty state view
class _EmptyView extends StatelessWidget {
  final VoidCallback onCreatePressed;
  final VoidCallback onScanPressed;

  const _EmptyView({
    required this.onCreatePressed,
    required this.onScanPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Icon(
            Icons.contact_page_outlined,
            size: 64,
            color: colorScheme.primary.withOpacity(0.5),
          ).animate().scale(duration: 600.ms),
          const SizedBox(height: 20),
          Text(
            'No Contacts Yet',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 8),
          Text(
            'Create or scan a business card to get started',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: onScanPressed,
                icon: const Icon(Icons.document_scanner),
                label: const Text('Scan Card'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ).animate().scale(delay: 600.ms),
              FilledButton.icon(
                onPressed: onCreatePressed,
                icon: const Icon(Icons.add),
                label: const Text('Create'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ).animate().scale(delay: 700.ms),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// Error view
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 20),
            Text(
              'Oops! Something went wrong',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
