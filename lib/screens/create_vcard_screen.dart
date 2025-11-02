import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vcard_model.dart';
import '../services/vcard_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/profile_image_picker.dart';
import '../widgets/category_selector.dart';
import '../utils/validators.dart';
import 'preview_screen.dart';

/// Fully responsive create/edit vCard screen
class CreateVCardScreen extends StatefulWidget {
  final String? vcardId;

  const CreateVCardScreen({super.key, this.vcardId});

  @override
  State<CreateVCardScreen> createState() => _CreateVCardScreenState();
}

class _CreateVCardScreenState extends State<CreateVCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _organizationController = TextEditingController();
  final _titleController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _websiteController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  VCardCategory _selectedCategory = VCardCategory.personal;
  bool _isLoading = false;
  bool _isEditMode = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    if (widget.vcardId != null) {
      _isEditMode = true;
      _loadVCard();
    }
  }

  void _loadVCard() {
    final vcard = context.read<VCardService>().getVCardById(widget.vcardId!);
    if (vcard != null) {
      _firstNameController.text = vcard.firstName;
      _lastNameController.text = vcard.lastName;
      _organizationController.text = vcard.organization ?? '';
      _titleController.text = vcard.title ?? '';
      _phoneController.text = vcard.phoneNumber ?? '';
      _emailController.text = vcard.email ?? '';
      _websiteController.text = vcard.website ?? '';
      _addressController.text = vcard.address ?? '';
      _notesController.text = vcard.notes ?? '';
      _photoPath = vcard.photoPath;
      _selectedCategory = vcard.category;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _organizationController.dispose();
    _titleController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    _notesController.dispose();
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
        title: Text(_isEditMode ? 'Edit Contact' : 'New Contact'),
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.visibility_outlined),
              onPressed: _previewVCard,
              tooltip: 'Preview',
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
                // Photo & Category Section
                _PhotoCategorySection(
                  photoPath: _photoPath,
                  initials: _getInitials(),
                  selectedCategory: _selectedCategory,
                  onPhotoSelected: (path) => setState(() => _photoPath = path),
                  onPhotoRemoved: () => setState(() => _photoPath = null),
                  onCategoryChanged: (cat) =>
                      setState(() => _selectedCategory = cat),
                  isSmallScreen: isSmallScreen,
                ),

                SizedBox(height: sectionSpacing),

                // Basic Information
                _FormSection(
                  title: 'Basic',
                  icon: Icons.person_outline,
                  isSmallScreen: isSmallScreen,
                  children: [
                    // Responsive name fields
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
                    CustomTextField(
                      label: 'Organization',
                      hint: 'Company name',
                      controller: _organizationController,
                      validator: Validators.validateOrganization,
                      prefixIcon: Icons.business,
                      isCompact: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    CustomTextField(
                      label: 'Job Title',
                      hint: 'Your position',
                      controller: _titleController,
                      validator: Validators.validateTitle,
                      prefixIcon: Icons.badge,
                      isCompact: isSmallScreen,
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
                    CustomTextField(
                      label: 'Phone',
                      hint: '+1 234 567 8900',
                      controller: _phoneController,
                      validator: Validators.validatePhone,
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      isCompact: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    CustomTextField(
                      label: 'Email',
                      hint: 'email@example.com',
                      controller: _emailController,
                      validator: Validators.validateEmail,
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      isCompact: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    CustomTextField(
                      label: 'Website',
                      hint: 'https://example.com',
                      controller: _websiteController,
                      validator: Validators.validateWebsite,
                      prefixIcon: Icons.language,
                      keyboardType: TextInputType.url,
                      isCompact: isSmallScreen,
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
                    CustomTextField(
                      label: 'Address',
                      hint: '123 Main St, City, State',
                      controller: _addressController,
                      validator: Validators.validateAddress,
                      prefixIcon: Icons.location_on,
                      maxLines: 2,
                      isCompact: isSmallScreen,
                    ),
                    SizedBox(height: verticalSpacing),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Additional information...',
                      controller: _notesController,
                      validator: Validators.validateNotes,
                      prefixIcon: Icons.note,
                      maxLines: 3,
                      maxLength: 500,
                      isCompact: isSmallScreen,
                    ),
                  ],
                ),

                SizedBox(height: sectionSpacing + 8),

                // Save Button
                FilledButton.icon(
                  onPressed: _isLoading ? null : _saveVCard,
                  icon: Icon(_isEditMode ? Icons.check : Icons.add, size: 20),
                  label: Text(_isEditMode ? 'Save Changes' : 'Create Contact'),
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

  String _getInitials() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    if (firstName.isEmpty && lastName.isEmpty) return '?';
    return (firstName.isNotEmpty ? firstName[0].toUpperCase() : '') +
        (lastName.isNotEmpty ? lastName[0].toUpperCase() : '');
  }

  Future<void> _saveVCard() async {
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

    try {
      final vcardService = context.read<VCardService>();
      VCard vcard;

      if (_isEditMode && widget.vcardId != null) {
        vcard = await vcardService.updateVCard(
          widget.vcardId!,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          organization: _organizationController.text.trim().isEmpty
              ? null
              : _organizationController.text.trim(),
          title: _titleController.text.trim().isEmpty
              ? null
              : _titleController.text.trim(),
          phoneNumber: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          website: _websiteController.text.trim().isEmpty
              ? null
              : _websiteController.text.trim(),
          address: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
          photoPath: _photoPath,
          category: _selectedCategory,
        );
      } else {
        vcard = await vcardService.createVCard(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          organization: _organizationController.text.trim().isEmpty
              ? null
              : _organizationController.text.trim(),
          title: _titleController.text.trim().isEmpty
              ? null
              : _titleController.text.trim(),
          phoneNumber: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          website: _websiteController.text.trim().isEmpty
              ? null
              : _websiteController.text.trim(),
          address: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
          photoPath: _photoPath,
          category: _selectedCategory,
        );
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PreviewScreen(vcardId: vcard.id),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving contact: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _previewVCard() {
    if (widget.vcardId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewScreen(vcardId: widget.vcardId!),
        ),
      );
    }
  }
}

/// Responsive name fields (stacks on small screens)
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

    if (shouldStack) {
      // Stack vertically on very small screens
      return Column(
        children: [
          CustomTextField(
            label: 'First Name *',
            hint: 'John',
            controller: firstNameController,
            validator: Validators.validateName,
            prefixIcon: Icons.person,
            isCompact: isSmallScreen,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Last Name *',
            hint: 'Doe',
            controller: lastNameController,
            validator: Validators.validateName,
            prefixIcon: Icons.person_outline,
            isCompact: isSmallScreen,
          ),
        ],
      );
    }

    // Side by side on larger screens
    return Row(
      children: [
        Expanded(
          child: CustomTextField(
            label: 'First Name *',
            hint: 'John',
            controller: firstNameController,
            validator: Validators.validateName,
            prefixIcon: Icons.person,
            isCompact: isSmallScreen,
          ),
        ),
        SizedBox(width: isSmallScreen ? 8 : 12),
        Expanded(
          child: CustomTextField(
            label: 'Last Name *',
            hint: 'Doe',
            controller: lastNameController,
            validator: Validators.validateName,
            prefixIcon: Icons.person_outline,
            isCompact: isSmallScreen,
          ),
        ),
      ],
    );
  }
}

/// Responsive photo and category section
class _PhotoCategorySection extends StatelessWidget {
  final String? photoPath;
  final String initials;
  final VCardCategory selectedCategory;
  final ValueChanged<String?> onPhotoSelected;
  final VoidCallback onPhotoRemoved;
  final ValueChanged<VCardCategory> onCategoryChanged;
  final bool isSmallScreen;

  const _PhotoCategorySection({
    required this.photoPath,
    required this.initials,
    required this.selectedCategory,
    required this.onPhotoSelected,
    required this.onPhotoRemoved,
    required this.onCategoryChanged,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final photoSize = isSmallScreen ? 80.0 : 100.0;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          // Photo picker
          SizedBox(
            height: photoSize,
            child: ProfileImagePicker(
              imagePath: photoPath,
              initials: initials,
              onImageSelected: onPhotoSelected,
              onImageRemoved: onPhotoRemoved,
            ),
          ),
          SizedBox(height: isSmallScreen ? 2 : 4),
          Text(
            'Tap to ${photoPath != null ? 'change' : 'add'} photo',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: isSmallScreen ? 10 : 11,
            ),
          ),
          SizedBox(height: isSmallScreen ? 12 : 16),
          Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
          SizedBox(height: isSmallScreen ? 12 : 16),

          // Category selector
          CategorySelector(
            selectedCategory: selectedCategory,
            onCategoryChanged: onCategoryChanged,
            showLabel: false,
          ),
        ],
      ),
    );
  }
}

/// Responsive form section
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
          // Section header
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

          // Form fields
          ...children,
        ],
      ),
    );
  }
}
