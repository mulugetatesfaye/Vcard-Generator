import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:vcard_generator/models/vcard_model.dart';
import '../services/card_scanner_service.dart';
import '../services/vcard_service.dart';
import '../widgets/loading_indicator.dart';
import 'create_vcard_screen.dart';
import 'preview_screen.dart';

/// Screen for scanning business cards with camera
class CardScannerScreen extends StatefulWidget {
  const CardScannerScreen({super.key});

  @override
  State<CardScannerScreen> createState() => _CardScannerScreenState();
}

class _CardScannerScreenState extends State<CardScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isProcessing = false;
  bool _isPickingFromGallery = false;
  String? _error;
  final CardScannerService _scannerService = CardScannerService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _scannerService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't manage camera lifecycle when picking from gallery
    if (_isPickingFromGallery) {
      return;
    }

    final controller = _cameraController;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _cameraController = null;
      if (mounted) {
        setState(() {
          _isInitialized = false;
        });
      }
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      // Dispose old controller if exists
      if (_cameraController != null) {
        await _cameraController!.dispose();
        _cameraController = null;
      }

      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        if (mounted) {
          setState(() {
            _error = 'No cameras available';
            _isInitialized = false;
          });
        }
        return;
      }

      _cameraController = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to initialize camera: $e';
          _isInitialized = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Business Card'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _pickFromGallery,
            tooltip: 'Pick from gallery',
          ),
        ],
      ),
      body: _buildBody(theme, colorScheme),
      bottomNavigationBar: _isInitialized && !_isProcessing
          ? _buildBottomBar(theme, colorScheme)
          : null,
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null) {
      return _buildError(theme, colorScheme);
    }

    if (!_isInitialized ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return const Center(
        child: LoadingIndicator(message: 'Initializing camera...'),
      );
    }

    if (_isProcessing) {
      return const Center(
        child: LoadingIndicator(message: 'Scanning business card...'),
      );
    }

    return Stack(
      children: [
        // Camera preview
        Center(
          child: AspectRatio(
            aspectRatio: _cameraController!.value.aspectRatio,
            child: CameraPreview(_cameraController!),
          ),
        ),

        // Overlay with guide
        CustomPaint(
          size: Size.infinite,
          painter: _ScannerOverlayPainter(colorScheme.primary),
        ),

        // Instructions
        Positioned(
          top: 20,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.credit_card, color: colorScheme.primary, size: 32),
                const SizedBox(height: 8),
                Text(
                  'Position card within frame',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Make sure text is clear and readable',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildError(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Camera Error',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _error = null;
                  _isInitialized = false;
                });
                _initializeCamera();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme, ColorScheme colorScheme) {
    return SafeArea(
      child: Container(
        color: Colors.black,
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Flash toggle
            _BottomButton(
              icon: Icons.flash_auto,
              label: 'Flash',
              onPressed: _toggleFlash,
            ),

            // Capture button
            GestureDetector(
              onTap: _captureAndScan,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),

            // Gallery
            _BottomButton(
              icon: Icons.photo_library,
              label: 'Gallery',
              onPressed: _pickFromGallery,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final currentMode = _cameraController!.value.flashMode;
      await _cameraController!.setFlashMode(
        currentMode == FlashMode.off ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      debugPrint('Error toggling flash: $e');
    }
  }

  Future<void> _captureAndScan() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isProcessing) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final image = await _cameraController!.takePicture();
      await _processImage(image.path);
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Failed to capture image: $e');
      }
    }
  }

  Future<void> _pickFromGallery() async {
    // Set flag to prevent camera lifecycle management
    setState(() => _isPickingFromGallery = true);

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (!mounted) return;

      setState(() => _isPickingFromGallery = false);

      if (image != null) {
        setState(() => _isProcessing = true);
        await _processImage(image.path);
      }
      // If user canceled, camera should still be working since we prevented disposal
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPickingFromGallery = false;
          _isProcessing = false;
        });
        _showError('Failed to pick image: $e');
      }
    }
  }

  Future<void> _processImage(String imagePath) async {
    try {
      final scannedData = await _scannerService.scanBusinessCard(imagePath);

      if (mounted) {
        setState(() => _isProcessing = false);
        _showScanResult(scannedData, imagePath);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Failed to scan card: $e');
      }
    }
  }

  void _showScanResult(ScannedCardData data, String imagePath) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ScanResultSheet(
        scannedData: data,
        imagePath: imagePath,
        onSave: (category) => _saveScannedCard(data, imagePath, category),
        onEdit: () => _editScannedCard(data, imagePath),
      ),
    );
  }

  Future<void> _saveScannedCard(
    ScannedCardData data,
    String imagePath,
    VCardCategory category,
  ) async {
    try {
      final vcardService = context.read<VCardService>();
      final vcard = await vcardService.createVCard(
        firstName: data.firstName.isEmpty ? 'Unknown' : data.firstName,
        lastName: data.lastName.isEmpty ? 'Contact' : data.lastName,
        organization: data.organization,
        title: data.title,
        phoneNumber: data.phoneNumber,
        email: data.email,
        website: data.website,
        address: data.address,
        photoPath: imagePath,
        category: category,
      );

      if (mounted) {
        Navigator.pop(context); // Close bottom sheet
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PreviewScreen(vcardId: vcard.id),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showError('Failed to save vCard: $e');
      }
    }
  }

  void _editScannedCard(ScannedCardData data, String imagePath) {
    Navigator.pop(context); // Close bottom sheet
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => CreateVCardScreen()),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

/// Bottom button widget
class _BottomButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _BottomButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon),
          color: Colors.white,
          iconSize: 28,
        ),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}

/// Scanner overlay painter
class _ScannerOverlayPainter extends CustomPainter {
  final Color color;

  _ScannerOverlayPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final cardWidth = size.width * 0.85;
    final cardHeight = cardWidth * 0.6; // Card aspect ratio
    final left = (size.width - cardWidth) / 2;
    final top = (size.height - cardHeight) / 2;

    // Draw semi-transparent overlay
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final cardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, cardWidth, cardHeight),
      const Radius.circular(16),
    );

    path.addRRect(cardRect);
    path.fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);

    // Draw border
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(cardRect, borderPaint);

    // Draw corner accents
    final accentPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    const cornerLength = 30.0;

    // Top-left
    canvas.drawLine(
      Offset(left, top),
      Offset(left + cornerLength, top),
      accentPaint,
    );
    canvas.drawLine(
      Offset(left, top),
      Offset(left, top + cornerLength),
      accentPaint,
    );

    // Top-right
    canvas.drawLine(
      Offset(left + cardWidth, top),
      Offset(left + cardWidth - cornerLength, top),
      accentPaint,
    );
    canvas.drawLine(
      Offset(left + cardWidth, top),
      Offset(left + cardWidth, top + cornerLength),
      accentPaint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(left, top + cardHeight),
      Offset(left + cornerLength, top + cardHeight),
      accentPaint,
    );
    canvas.drawLine(
      Offset(left, top + cardHeight),
      Offset(left, top + cardHeight - cornerLength),
      accentPaint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(left + cardWidth, top + cardHeight),
      Offset(left + cardWidth - cornerLength, top + cardHeight),
      accentPaint,
    );
    canvas.drawLine(
      Offset(left + cardWidth, top + cardHeight),
      Offset(left + cardWidth, top + cardHeight - cornerLength),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Scan result bottom sheet
class _ScanResultSheet extends StatefulWidget {
  final ScannedCardData scannedData;
  final String imagePath;
  final Function(VCardCategory) onSave;
  final VoidCallback onEdit;

  const _ScanResultSheet({
    required this.scannedData,
    required this.imagePath,
    required this.onSave,
    required this.onEdit,
  });

  @override
  State<_ScanResultSheet> createState() => _ScanResultSheetState();
}

class _ScanResultSheetState extends State<_ScanResultSheet> {
  VCardCategory _selectedCategory = VCardCategory.business;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final data = widget.scannedData;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Row(
                children: [
                  Icon(
                    data.hasGoodData ? Icons.check_circle : Icons.warning,
                    color: data.hasGoodData ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      data.hasGoodData ? 'Scan Successful!' : 'Scan Complete',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              if (!data.hasGoodData) ...[
                const SizedBox(height: 8),
                Text(
                  'Some information may be missing. You can edit it later.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.orange,
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Scanned data preview
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (data.firstName.isNotEmpty || data.lastName.isNotEmpty)
                      _DataRow(
                        icon: Icons.person,
                        label: 'Name',
                        value: '${data.firstName} ${data.lastName}',
                      ),
                    if (data.organization != null)
                      _DataRow(
                        icon: Icons.business,
                        label: 'Organization',
                        value: data.organization!,
                      ),
                    if (data.title != null)
                      _DataRow(
                        icon: Icons.work,
                        label: 'Title',
                        value: data.title!,
                      ),
                    if (data.phoneNumber != null)
                      _DataRow(
                        icon: Icons.phone,
                        label: 'Phone',
                        value: data.phoneNumber!,
                      ),
                    if (data.email != null)
                      _DataRow(
                        icon: Icons.email,
                        label: 'Email',
                        value: data.email!,
                      ),
                    if (data.website != null)
                      _DataRow(
                        icon: Icons.language,
                        label: 'Website',
                        value: data.website!,
                      ),
                    if (data.address != null)
                      _DataRow(
                        icon: Icons.location_on,
                        label: 'Address',
                        value: data.address!,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Category selector
              Text(
                'Select Category',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: VCardCategory.values.take(4).map((category) {
                  final isSelected = category == _selectedCategory;
                  return InkWell(
                    onTap: () => setState(() => _selectedCategory = category),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? category.color
                            : category.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: category.color,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            category.icon,
                            size: 16,
                            color: isSelected ? Colors.white : category.color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            category.label,
                            style: TextStyle(
                              color: isSelected ? Colors.white : category.color,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onEdit,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => widget.onSave(_selectedCategory),
                      icon: const Icon(Icons.save),
                      label: const Text('Save Contact'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
