import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/user_profile.dart';
import '../services/user_profile_service.dart';
import '../widgets/loading_indicator.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _jobTitleController;
  late TextEditingController _companyController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _websiteController;
  late TextEditingController _addressController;

  String? _photoPath;
  BusinessCardTheme _selectedTheme = BusinessCardTheme.modern;
  bool _isLoading = false;

  // NEW: Advanced customization options
  bool _showAdvancedCustomization = false;
  Color? _customPrimaryColor;
  Color? _customAccentColor;
  bool _showQROnCard = true;
  bool _showPhotoOnCard = true;
  String _cardLayout = 'standard'; // standard, compact, detailed

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(
      text: widget.profile.firstName,
    );
    _lastNameController = TextEditingController(text: widget.profile.lastName);
    _jobTitleController = TextEditingController(text: widget.profile.jobTitle);
    _companyController = TextEditingController(text: widget.profile.company);
    _emailController = TextEditingController(text: widget.profile.email);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _websiteController = TextEditingController(text: widget.profile.website);
    _addressController = TextEditingController(text: widget.profile.address);
    _photoPath = widget.profile.photoPath;
    _selectedTheme = widget.profile.cardTheme;

    _customPrimaryColor = widget.profile.customPrimaryColor;
    _customAccentColor = widget.profile.customAccentColor;
    _showQROnCard = widget.profile.showQROnCard;
    _showPhotoOnCard = widget.profile.showPhotoOnCard;
    _cardLayout = widget.profile.cardLayout;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _jobTitleController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive values
    final isSmallScreen = screenWidth < 360;
    final horizontalPadding = isSmallScreen ? 12.0 : 16.0;
    final verticalSpacing = isSmallScreen ? 10.0 : 12.0;
    final sectionSpacing = isSmallScreen ? 12.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.all(horizontalPadding),
              children: [
                // Photo Section
                _PhotoSection(
                  photoPath: _photoPath,
                  initials: _getInitials(),
                  onPhotoSelected: (path) => setState(() => _photoPath = path),
                  onPhotoRemoved: () => setState(() => _photoPath = null),
                  isSmallScreen: isSmallScreen,
                ),

                SizedBox(height: sectionSpacing),

                // Basic Information
                _FormSection(
                  title: 'Basic',
                  icon: Icons.person_outline,
                  isSmallScreen: isSmallScreen,
                  children: [
                    _ResponsiveNameFields(
                      firstNameController: _firstNameController,
                      lastNameController: _lastNameController,
                      screenWidth: screenWidth,
                    ),
                  ],
                ),

                SizedBox(height: sectionSpacing),

                // Professional
                _FormSection(
                  title: 'Professional',
                  icon: Icons.work_outline,
                  isSmallScreen: isSmallScreen,
                  children: [
                    _buildTextField(
                      label: 'Job Title',
                      hint: 'Your position',
                      controller: _jobTitleController,
                      prefixIcon: Icons.badge,
                      isSmallScreen: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    _buildTextField(
                      label: 'Company',
                      hint: 'Company name',
                      controller: _companyController,
                      prefixIcon: Icons.business,
                      isSmallScreen: isSmallScreen,
                    ),
                  ],
                ),

                SizedBox(height: sectionSpacing),

                // Contact Details
                _FormSection(
                  title: 'Contact',
                  icon: Icons.contact_phone_outlined,
                  isSmallScreen: isSmallScreen,
                  children: [
                    _buildTextField(
                      label: 'Phone',
                      hint: '+1 234 567 8900',
                      controller: _phoneController,
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      isSmallScreen: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    _buildTextField(
                      label: 'Email',
                      hint: 'email@example.com',
                      controller: _emailController,
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      isSmallScreen: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    _buildTextField(
                      label: 'Website',
                      hint: 'https://example.com',
                      controller: _websiteController,
                      prefixIcon: Icons.language,
                      keyboardType: TextInputType.url,
                      isSmallScreen: isSmallScreen,
                    ),
                  ],
                ),

                SizedBox(height: sectionSpacing),

                // Additional
                _FormSection(
                  title: 'Additional',
                  icon: Icons.more_horiz,
                  isSmallScreen: isSmallScreen,
                  children: [
                    _buildTextField(
                      label: 'Address',
                      hint: '123 Main St, City, State',
                      controller: _addressController,
                      prefixIcon: Icons.location_on,
                      maxLines: 2,
                      isSmallScreen: isSmallScreen,
                    ),
                  ],
                ),

                SizedBox(height: sectionSpacing),

                // NEW: Card Design Customization (Collapsible)
                _CardDesignSection(
                  selectedTheme: _selectedTheme,
                  isExpanded: _showAdvancedCustomization,
                  onThemeChanged: (theme) =>
                      setState(() => _selectedTheme = theme),
                  onExpandChanged: (expanded) =>
                      setState(() => _showAdvancedCustomization = expanded),
                  customPrimaryColor: _customPrimaryColor,
                  customAccentColor: _customAccentColor,
                  showQROnCard: _showQROnCard,
                  showPhotoOnCard: _showPhotoOnCard,
                  cardLayout: _cardLayout,
                  onPrimaryColorChanged: (color) =>
                      setState(() => _customPrimaryColor = color),
                  onAccentColorChanged: (color) =>
                      setState(() => _customAccentColor = color),
                  onShowQRChanged: (value) =>
                      setState(() => _showQROnCard = value),
                  onShowPhotoChanged: (value) =>
                      setState(() => _showPhotoOnCard = value),
                  onLayoutChanged: (layout) =>
                      setState(() => _cardLayout = layout),
                  isSmallScreen: isSmallScreen,
                ),

                SizedBox(height: sectionSpacing + 8),

                // Save Button
                FilledButton.icon(
                  onPressed: _isLoading ? null : _saveProfile,
                  icon: const Icon(Icons.check, size: 20),
                  label: const Text('Save Changes'),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: isSmallScreen ? 12 : 14,
                    ),
                  ),
                ),

                SizedBox(height: isSmallScreen ? 8 : 12),

                // Required note
                Center(
                  child: Text(
                    '* Required fields',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: isSmallScreen ? 10 : 11,
                    ),
                  ),
                ),

                SizedBox(height: isSmallScreen ? 16 : 24),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const LoadingIndicator(message: 'Saving...'),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool isSmallScreen = false,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefixIcon, size: isSmallScreen ? 20 : 22),
        border: const OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 12 : 16,
          vertical: isSmallScreen ? 12 : 16,
        ),
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(fontSize: isSmallScreen ? 14 : 15),
    );
  }

  String _getInitials() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    if (firstName.isEmpty && lastName.isEmpty) return '?';
    return (firstName.isNotEmpty ? firstName[0].toUpperCase() : '') +
        (lastName.isNotEmpty ? lastName[0].toUpperCase() : '');
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fix the errors in the form'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final updatedProfile = widget.profile.copyWith(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      jobTitle: _jobTitleController.text.trim().isEmpty
          ? null
          : _jobTitleController.text.trim(),
      company: _companyController.text.trim().isEmpty
          ? null
          : _companyController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      website: _websiteController.text.trim().isEmpty
          ? null
          : _websiteController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      photoPath: _photoPath,
      cardTheme: _selectedTheme,
      // NEW: Save customization options
      customPrimaryColor: _customPrimaryColor,
      customAccentColor: _customAccentColor,
      showQROnCard: _showQROnCard,
      showPhotoOnCard: _showPhotoOnCard,
      cardLayout: _cardLayout,
    );

    try {
      await context.read<UserProfileService>().updateProfile(updatedProfile);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save profile: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

/// NEW: Card Design Customization Section (Collapsible)
class _CardDesignSection extends StatelessWidget {
  final BusinessCardTheme selectedTheme;
  final bool isExpanded;
  final ValueChanged<BusinessCardTheme> onThemeChanged;
  final ValueChanged<bool> onExpandChanged;
  final Color? customPrimaryColor;
  final Color? customAccentColor;
  final bool showQROnCard;
  final bool showPhotoOnCard;
  final String cardLayout;
  final ValueChanged<Color?> onPrimaryColorChanged;
  final ValueChanged<Color?> onAccentColorChanged;
  final ValueChanged<bool> onShowQRChanged;
  final ValueChanged<bool> onShowPhotoChanged;
  final ValueChanged<String> onLayoutChanged;
  final bool isSmallScreen;

  const _CardDesignSection({
    required this.selectedTheme,
    required this.isExpanded,
    required this.onThemeChanged,
    required this.onExpandChanged,
    required this.customPrimaryColor,
    required this.customAccentColor,
    required this.showQROnCard,
    required this.showPhotoOnCard,
    required this.cardLayout,
    required this.onPrimaryColorChanged,
    required this.onAccentColorChanged,
    required this.onShowQRChanged,
    required this.onShowPhotoChanged,
    required this.onLayoutChanged,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 14),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Header (always visible)
          InkWell(
            onTap: () => onExpandChanged(!isExpanded),
            borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 14),
            child: Padding(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isSmallScreen ? 5 : 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colorScheme.primary, colorScheme.tertiary],
                      ),
                      borderRadius: BorderRadius.circular(
                        isSmallScreen ? 6 : 8,
                      ),
                    ),
                    child: Icon(
                      Icons.palette,
                      size: isSmallScreen ? 14 : 16,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: isSmallScreen ? 8 : 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Card Design',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: isSmallScreen ? 13 : 14,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedTheme.displayName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontSize: isSmallScreen ? 11 : 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),

          // Expandable content
          if (isExpanded) ...[
            Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
            Padding(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Theme selector
                  Text(
                    'Choose Theme',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isSmallScreen ? 11 : 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ThemeSelector(
                    selectedTheme: selectedTheme,
                    onThemeChanged: onThemeChanged,
                    isSmallScreen: isSmallScreen,
                  ),

                  const SizedBox(height: 20),

                  // Advanced options label
                  Row(
                    children: [
                      Icon(Icons.tune, size: 16, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Advanced Options',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: isSmallScreen ? 11 : 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Card layout selector
                  _LayoutSelector(
                    selectedLayout: cardLayout,
                    onLayoutChanged: onLayoutChanged,
                    isSmallScreen: isSmallScreen,
                  ),

                  const SizedBox(height: 16),

                  // Toggle options
                  _ToggleOption(
                    label: 'Show Photo on Card',
                    value: showPhotoOnCard,
                    onChanged: onShowPhotoChanged,
                    icon: Icons.image,
                    isSmallScreen: isSmallScreen,
                  ),
                  const SizedBox(height: 8),
                  _ToggleOption(
                    label: 'Show QR Code on Card',
                    value: showQROnCard,
                    onChanged: onShowQRChanged,
                    icon: Icons.qr_code,
                    isSmallScreen: isSmallScreen,
                  ),

                  const SizedBox(height: 16),

                  // Color customization
                  Text(
                    'Custom Colors (Optional)',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isSmallScreen ? 11 : 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Override theme colors with your brand colors',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: isSmallScreen ? 10 : 11,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _ColorPicker(
                          label: 'Primary',
                          color: customPrimaryColor,
                          onColorChanged: onPrimaryColorChanged,
                          isSmallScreen: isSmallScreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ColorPicker(
                          label: 'Accent',
                          color: customAccentColor,
                          onColorChanged: onAccentColorChanged,
                          isSmallScreen: isSmallScreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Theme selector widget
class _ThemeSelector extends StatelessWidget {
  final BusinessCardTheme selectedTheme;
  final ValueChanged<BusinessCardTheme> onThemeChanged;
  final bool isSmallScreen;

  const _ThemeSelector({
    required this.selectedTheme,
    required this.onThemeChanged,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: isSmallScreen ? 6 : 8,
      runSpacing: isSmallScreen ? 6 : 8,
      children: BusinessCardTheme.values.map((theme) {
        final isSelected = theme == selectedTheme;
        return _ThemeChip(
          theme: theme,
          isSelected: isSelected,
          onTap: () => onThemeChanged(theme),
          isSmallScreen: isSmallScreen,
        );
      }).toList(),
    );
  }
}

/// Individual theme chip
class _ThemeChip extends StatelessWidget {
  final BusinessCardTheme theme;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSmallScreen;

  const _ThemeChip({
    required this.theme,
    required this.isSelected,
    required this.onTap,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 10 : 12,
          vertical: isSmallScreen ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 10),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              theme.icon,
              size: isSmallScreen ? 14 : 16,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              theme.displayName,
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Layout selector
class _LayoutSelector extends StatelessWidget {
  final String selectedLayout;
  final ValueChanged<String> onLayoutChanged;
  final bool isSmallScreen;

  const _LayoutSelector({
    required this.selectedLayout,
    required this.onLayoutChanged,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final layouts = {
      'standard': {'label': 'Standard', 'icon': Icons.credit_card},
      'compact': {'label': 'Compact', 'icon': Icons.compress},
      'detailed': {'label': 'Detailed', 'icon': Icons.list_alt},
    };

    return Row(
      children: layouts.entries.map((entry) {
        final isSelected = selectedLayout == entry.key;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onLayoutChanged(entry.key),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(
                            context,
                          ).colorScheme.outline.withOpacity(0.3),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      entry.value['icon'] as IconData,
                      size: isSmallScreen ? 20 : 22,
                      color: isSelected
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.value['label'] as String,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : 11,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? Theme.of(context).colorScheme.secondary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Toggle option widget
class _ToggleOption extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;
  final bool isSmallScreen;

  const _ToggleOption({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.icon,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 10 : 12,
          vertical: isSmallScreen ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: isSmallScreen ? 16 : 18,
              color: value ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 13,
                  fontWeight: value ? FontWeight.w600 : FontWeight.w500,
                  color: value
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Color picker widget
class _ColorPicker extends StatelessWidget {
  final String label;
  final Color? color;
  final ValueChanged<Color?> onColorChanged;
  final bool isSmallScreen;

  const _ColorPicker({
    required this.label,
    required this.color,
    required this.onColorChanged,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final predefinedColors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 11 : 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              // Selected color display
              InkWell(
                onTap: () => _showColorPicker(context, predefinedColors),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: color ?? colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: colorScheme.outline.withOpacity(0.3),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      color == null ? 'Tap to select' : 'Selected',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : 11,
                        color: color == null
                            ? colorScheme.onSurfaceVariant
                            : _getContrastColor(color!),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              if (color != null) ...[
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: () => onColorChanged(null),
                  icon: const Icon(Icons.clear, size: 14),
                  label: const Text('Reset'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showColorPicker(BuildContext context, List<Color> colors) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select $label Color'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: colors.map((c) {
            return InkWell(
              onTap: () {
                onColorChanged(c);
                Navigator.pop(context);
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color == c ? Colors.white : Colors.grey.shade300,
                    width: color == c ? 3 : 1,
                  ),
                ),
                child: color == c
                    ? const Icon(Icons.check, color: Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Color _getContrastColor(Color background) {
    return background.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }
}

/// Responsive name fields
class _ResponsiveNameFields extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final double screenWidth;

  const _ResponsiveNameFields({
    required this.firstNameController,
    required this.lastNameController,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = screenWidth < 360;
    final shouldStack = screenWidth < 340;

    Widget buildNameField({
      required String label,
      required String hint,
      required TextEditingController controller,
      required IconData icon,
      String? Function(String?)? validator,
    }) {
      return TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: isSmallScreen ? 20 : 22),
          border: const OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 12 : 16,
            vertical: isSmallScreen ? 12 : 16,
          ),
        ),
        style: TextStyle(fontSize: isSmallScreen ? 14 : 15),
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Required';
              }
              return null;
            },
      );
    }

    if (shouldStack) {
      return Column(
        children: [
          buildNameField(
            label: 'First Name *',
            hint: 'John',
            controller: firstNameController,
            icon: Icons.person,
          ),
          const SizedBox(height: 12),
          buildNameField(
            label: 'Last Name *',
            hint: 'Doe',
            controller: lastNameController,
            icon: Icons.person_outline,
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: buildNameField(
            label: 'First Name *',
            hint: 'John',
            controller: firstNameController,
            icon: Icons.person,
          ),
        ),
        SizedBox(width: isSmallScreen ? 8 : 12),
        Expanded(
          child: buildNameField(
            label: 'Last Name *',
            hint: 'Doe',
            controller: lastNameController,
            icon: Icons.person_outline,
          ),
        ),
      ],
    );
  }
}

/// Photo section
class _PhotoSection extends StatelessWidget {
  final String? photoPath;
  final String initials;
  final ValueChanged<String?> onPhotoSelected;
  final VoidCallback onPhotoRemoved;
  final bool isSmallScreen;

  const _PhotoSection({
    required this.photoPath,
    required this.initials,
    required this.onPhotoSelected,
    required this.onPhotoRemoved,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final photoSize = isSmallScreen ? 100.0 : 120.0;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _showPhotoOptions(context),
            child: Stack(
              children: [
                Container(
                  width: photoSize,
                  height: photoSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primaryContainer,
                    image: photoPath != null
                        ? DecorationImage(
                            image: FileImage(File(photoPath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: photoPath == null
                      ? Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontSize: photoSize * 0.35,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: isSmallScreen ? 18 : 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 12),
          Text(
            'Tap to ${photoPath != null ? 'change' : 'add'} photo',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: isSmallScreen ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showPhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(context, ImageSource.gallery);
              },
            ),
            if (photoPath != null)
              ListTile(
                leading: Icon(
                  Icons.delete,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  'Remove Photo',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onPhotoRemoved();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      onPhotoSelected(image.path);
    }
  }
}

/// Form section
class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool isSmallScreen;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 14),
        border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 5 : 6),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 8),
                ),
                child: Icon(
                  icon,
                  size: isSmallScreen ? 14 : 16,
                  color: colorScheme.primary,
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 10),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: isSmallScreen ? 13 : 14,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 10 : 14),
          ...children,
        ],
      ),
    );
  }
}
