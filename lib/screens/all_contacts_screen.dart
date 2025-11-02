import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vcard_generator/models/vcard_model.dart';
import '../services/vcard_service.dart';
import '../widgets/vcard_card.dart';
import '../widgets/loading_indicator.dart';
import 'preview_screen.dart';
import 'create_vcard_screen.dart';

/// Screen displaying all contacts with category filtering
class AllContactsScreen extends StatefulWidget {
  const AllContactsScreen({super.key});

  @override
  State<AllContactsScreen> createState() => _AllContactsScreenState();
}

class _AllContactsScreenState extends State<AllContactsScreen> {
  VCardCategory? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Contacts'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _toggleSearch(),
            tooltip: 'Search',
          ),
        ],
      ),
      body: Consumer<VCardService>(
        builder: (context, vcardService, child) {
          if (vcardService.isLoading) {
            return const LoadingIndicator(message: 'Loading contacts...');
          }

          if (vcardService.error != null) {
            return _ErrorView(
              message: vcardService.error!,
              onRetry: () => vcardService.loadVCards(),
            );
          }

          return _buildContent(context, vcardService);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, VCardService vcardService) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    if (!vcardService.hasVCards) {
      return _EmptyView(onCreatePressed: () => _navigateToCreate(context));
    }

    // Filter vCards by category and search
    var vcards = _selectedCategory == null
        ? vcardService.vcards
        : vcardService.getVCardsByCategory(_selectedCategory!);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      vcards = vcards.where((vcard) {
        final query = _searchQuery.toLowerCase();
        return vcard.fullName.toLowerCase().contains(query) ||
            (vcard.organization?.toLowerCase().contains(query) ?? false) ||
            (vcard.email?.toLowerCase().contains(query) ?? false) ||
            (vcard.phoneNumber?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return Column(
      children: [
        // Search bar (if active)
        if (_searchController.text.isNotEmpty || _searchQuery.isNotEmpty)
          _SearchBar(
            controller: _searchController,
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
            onClear: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
            },
          ).animate().fadeIn().slideY(begin: -0.2, end: 0),

        // Category filter chips
        if (vcardService.hasVCards)
          _CategoryChips(
            selectedCategory: _selectedCategory,
            onCategoryChanged: (category) {
              setState(() => _selectedCategory = category);
            },
            categoryCounts: vcardService.getCategoryCounts(),
            isSmallScreen: isSmallScreen,
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

        // Contacts list
        Expanded(
          child: vcards.isEmpty
              ? _EmptyFilterView(
                  searchQuery: _searchQuery,
                  category: _selectedCategory,
                  onClearFilters: () {
                    setState(() {
                      _selectedCategory = null;
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // List header
                    Padding(
                          padding: EdgeInsets.fromLTRB(
                            isSmallScreen ? 16 : 20,
                            isSmallScreen ? 12 : 16,
                            isSmallScreen ? 16 : 20,
                            isSmallScreen ? 8 : 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _selectedCategory?.icon ??
                                    Icons.contacts_outlined,
                                size: isSmallScreen ? 20 : 22,
                                color:
                                    _selectedCategory?.color ??
                                    Theme.of(context).colorScheme.primary,
                              ),
                              SizedBox(width: isSmallScreen ? 8 : 10),
                              Expanded(
                                child: Text(
                                  _selectedCategory == null
                                      ? 'All Contacts'
                                      : '${_selectedCategory!.label} Contacts',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isSmallScreen ? 8 : 10,
                                  vertical: isSmallScreen ? 4 : 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (_selectedCategory?.color ??
                                              Theme.of(
                                                context,
                                              ).colorScheme.primary)
                                          .withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${vcards.length}',
                                  style: TextStyle(
                                    color:
                                        _selectedCategory?.color ??
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isSmallScreen ? 11 : 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 200.ms)
                        .slideX(begin: -0.1, end: 0),

                    // Contacts list
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => vcardService.loadVCards(),
                        child: ListView.builder(
                          padding: EdgeInsets.only(
                            bottom: isSmallScreen ? 16 : 20,
                          ),
                          itemCount: vcards.length,
                          itemBuilder: (context, index) {
                            final vcard = vcards[index];
                            return VCardCard(
                              vcard: vcard,
                              onTap: () =>
                                  _navigateToPreview(context, vcard.id),
                              onShare: () => _shareVCard(context, vcard.id),
                              onDelete: () => _confirmDelete(context, vcard.id),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  void _toggleSearch() {
    setState(() {
      if (_searchQuery.isEmpty && _searchController.text.isEmpty) {
        // Show search bar
        _searchController.text = ' '; // Trigger display
        // Focus will be handled by the search bar widget
      } else {
        // Clear search
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateVCardScreen()),
    );
  }

  void _navigateToPreview(BuildContext context, String vcardId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PreviewScreen(vcardId: vcardId)),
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
}

/// Search Bar Widget
class _SearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    // Auto-focus when search bar appears
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: 'Search contacts...',
          prefixIcon: Icon(Icons.search, color: colorScheme.primary),
          suffixIcon: widget.controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: widget.onClear,
                )
              : null,
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

/// Category filter chips
class _CategoryChips extends StatelessWidget {
  final VCardCategory? selectedCategory;
  final ValueChanged<VCardCategory?> onCategoryChanged;
  final Map<VCardCategory, int> categoryCounts;
  final bool isSmallScreen;

  const _CategoryChips({
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.categoryCounts,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12 : 16,
        vertical: isSmallScreen ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _CategoryChip(
              label: 'All',
              count: categoryCounts.values.fold(0, (sum, count) => sum + count),
              icon: Icons.grid_view_rounded,
              color: colorScheme.primary,
              isSelected: selectedCategory == null,
              onTap: () => onCategoryChanged(null),
              isSmallScreen: isSmallScreen,
            ),
            ...VCardCategory.values.map((category) {
              final count = categoryCounts[category] ?? 0;
              if (count == 0) return const SizedBox.shrink();

              return _CategoryChip(
                label: category.label,
                count: count,
                icon: category.icon,
                color: category.color,
                isSelected: selectedCategory == category,
                onTap: () => onCategoryChanged(category),
                isSmallScreen: isSmallScreen,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSmallScreen;

  const _CategoryChip({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(right: isSmallScreen ? 6 : 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 10 : 12,
            vertical: isSmallScreen ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color : color.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: isSmallScreen ? 14 : 16,
                color: isSelected ? Colors.white : color,
              ),
              SizedBox(width: isSmallScreen ? 4 : 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isSelected ? Colors.white : color,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: isSmallScreen ? 12 : 13,
                ),
              ),
              SizedBox(width: isSmallScreen ? 3 : 4),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 5 : 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.25)
                      : color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isSelected ? Colors.white : color,
                    fontWeight: FontWeight.w600,
                    fontSize: isSmallScreen ? 9 : 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty state view (no contacts at all)
class _EmptyView extends StatelessWidget {
  final VoidCallback onCreatePressed;

  const _EmptyView({required this.onCreatePressed});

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
              'Start by creating your first contact',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreatePressed,
              icon: const Icon(Icons.add),
              label: const Text('Create Contact'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ).animate().scale(delay: 600.ms),
          ],
        ),
      ),
    );
  }
}

/// Empty filter view (no results for current filter)
class _EmptyFilterView extends StatelessWidget {
  final String searchQuery;
  final VCardCategory? category;
  final VoidCallback onClearFilters;

  const _EmptyFilterView({
    required this.searchQuery,
    required this.category,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String message;
    if (searchQuery.isNotEmpty && category != null) {
      message =
          'No ${category!.label.toLowerCase()} contacts found for "$searchQuery"';
    } else if (searchQuery.isNotEmpty) {
      message = 'No contacts found for "$searchQuery"';
    } else if (category != null) {
      message = 'No ${category!.label.toLowerCase()} contacts found';
    } else {
      message = 'No contacts found';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: 20),
            Text(
              'No Results',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onClearFilters,
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear Filters'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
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
