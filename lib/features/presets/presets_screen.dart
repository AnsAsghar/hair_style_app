import 'dart:io';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/models/preset_models.dart';
import '../../core/models/style_models.dart';
import '../preview/hair_preview_service.dart';
import '../preview/preview_controller.dart';
import 'presets_controller.dart';

class PresetsScreen extends ConsumerStatefulWidget {
  const PresetsScreen({super.key});

  @override
  ConsumerState<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends ConsumerState<PresetsScreen> {
  HairTexture? selectedTexture;
  bool showPopularOnly = false;

  @override
  Widget build(BuildContext context) {
    final presetsAsync = ref.watch(presetsControllerProvider);
    final presetsController = ref.read(presetsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Actual Models'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Column(
        children: [
          _FilterSection(
            selectedTexture: selectedTexture,
            showPopularOnly: showPopularOnly,
            onTextureChanged: (texture) {
              setState(() => selectedTexture = texture);
              _applyFilter(presetsController);
            },
            onPopularToggled: (popular) {
              setState(() => showPopularOnly = popular);
              _applyFilter(presetsController);
            },
          ),
          Expanded(
            child: presetsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading presets: $error'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => presetsController.loadPresets(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (presets) => presets.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 48),
                          SizedBox(height: 16),
                          Text('No presets found for current filters'),
                        ],
                      ),
                    )
                  : _PresetsGrid(presets: presets),
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilter(PresetsController controller) {
    final filter = PresetFilter(
      hairTexture: selectedTexture,
      popularOnly: showPopularOnly,
    );
    controller.applyFilter(filter);
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.selectedTexture,
    required this.showPopularOnly,
    required this.onTextureChanged,
    required this.onPopularToggled,
  });

  final HairTexture? selectedTexture;
  final bool showPopularOnly;
  final ValueChanged<HairTexture?> onTextureChanged;
  final ValueChanged<bool> onPopularToggled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filters',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Popular'),
                selected: showPopularOnly,
                onSelected: onPopularToggled,
              ),
              ...HairTexture.values.map(
                (texture) => FilterChip(
                  label: Text(texture.displayName),
                  selected: selectedTexture == texture,
                  onSelected: (selected) {
                    onTextureChanged(selected ? texture : null);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PresetsGrid extends ConsumerWidget {
  const _PresetsGrid({required this.presets});

  final List<StylePreset> presets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final preset = presets[index];
        return _PresetCard(
          preset: preset,
          onTap: () => _applyPreset(context, ref, preset),
        );
      },
    );
  }

  void _applyPreset(BuildContext context, WidgetRef ref, StylePreset preset) {
    final previewController = ref.read(previewControllerProvider.notifier);

    // Apply the preset settings
    previewController.updateFadeStyle(preset.styleSettings.fadeStyle);
    previewController.updateHeight(preset.styleSettings.height);
    previewController.updateContrast(preset.styleSettings.contrast);
    previewController.updateSmoothness(preset.styleSettings.smoothness);
    previewController.updateLineup(preset.styleSettings.lineup);
    previewController.updateEmphasiseSide(preset.styleSettings.emphasiseSide);

    // Show toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Preset "${preset.name}" applied'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );

    // Return to preview
    context.pop();
  }
}

class _PresetCard extends ConsumerStatefulWidget {
  const _PresetCard({
    required this.preset,
    required this.onTap,
  });

  final StylePreset preset;
  final VoidCallback onTap;

  @override
  ConsumerState<_PresetCard> createState() => _PresetCardState();
}

class _PresetCardState extends ConsumerState<_PresetCard> {
  String? _aiGeneratedImageUrl;
  bool _isGenerating = false;
  // bool _hasError = false;

  @override
  void initState() {
    super.initState();
    // Use Future.microtask to avoid provider modification during build
    Future.microtask(() => _generateAIImage());
  }

  Future<void> _generateAIImage() async {
    final previewState = ref.read(previewControllerProvider);
    if (previewState.imagePath == null) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      final previewService = ref.read(hairPreviewServiceProvider);
      final original = await File(previewState.imagePath!).readAsBytes();
      final aiBytes = await previewService.generatePreviewBytes(
        originalPng: original,
        fadeStyle: widget.preset.styleSettings.fadeStyle,
      );

      if (mounted) {
        setState(() {
          _aiGeneratedImageUrl = aiBytes != null
              ? 'data:image/png;base64,' + base64Encode(aiBytes)
              : null;
          _isGenerating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _getPresetGradient(
                        widget.preset.styleSettings.fadeStyle),
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // AI-generated model image or fallback
                    _buildModelImage(),
                    // Loading indicator
                    if (_isGenerating)
                      Container(
                        color: Colors.black26,
                        child: const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    // Style pattern overlay (only for fallback)
                    if (_aiGeneratedImageUrl == null && !_isGenerating)
                      CustomPaint(
                        painter: _PresetStylePainter(
                            widget.preset.styleSettings.fadeStyle),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.preset.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.preset.isPopular)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Popular',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.preset.styleSettings.fadeStyle.displayName} • ${widget.preset.styleSettings.height.round()}% height',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                    if (widget.preset.styleSettings.lineup) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Line-up On',
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelImage() {
    if (_aiGeneratedImageUrl != null) {
      // Show AI-generated model image
      return Image.network(
        _aiGeneratedImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
      );
    } else {
      // Show fallback with user image and style overlay
      return _buildFallbackImage();
    }
  }

  Widget _buildFallbackImage() {
    final previewState = ref.read(previewControllerProvider);

    if (previewState.imagePath == null) {
      // No user image available, use placeholder
      return Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
                _getModelImageUrl(widget.preset.styleSettings.fadeStyle)),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.3),
              BlendMode.darken,
            ),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors:
                  _getStyleOverlayColors(widget.preset.styleSettings.fadeStyle),
            ),
          ),
        ),
      );
    } else {
      // Use user's image with style overlay
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildUserImage(previewState.imagePath!),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _getStyleOverlayColors(
                    widget.preset.styleSettings.fadeStyle),
              ),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildUserImage(String imagePath) {
    if (kIsWeb) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Theme.of(context).colorScheme.surfaceVariant,
          child: const Icon(Icons.person, size: 32),
        ),
      );
    } else {
      return Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Theme.of(context).colorScheme.surfaceVariant,
          child: const Icon(Icons.person, size: 32),
        ),
      );
    }
  }

  List<Color> _getPresetGradient(FadeStyle style) {
    switch (style) {
      case FadeStyle.low:
        return [Colors.brown.shade200, Colors.brown.shade800];
      case FadeStyle.mid:
        return [Colors.grey.shade300, Colors.grey.shade800];
      case FadeStyle.high:
        return [Colors.grey.shade200, Colors.black];
      case FadeStyle.drop:
        return [Colors.brown.shade300, Colors.brown.shade900];
      case FadeStyle.burst:
        return [Colors.grey.shade400, Colors.grey.shade900];
      case FadeStyle.skin:
        return [Colors.brown.shade400, Colors.brown.shade900];
      case FadeStyle.taper:
        return [Colors.grey.shade300, Colors.black87];
      case FadeStyle.temple:
        return [Colors.brown.shade200, Colors.brown.shade700];
    }
  }

  String _getModelImageUrl(FadeStyle style) {
    // Using placeholder images from a free service that provides professional headshots
    const baseUrl = 'https://images.unsplash.com/photo-';

    switch (style) {
      case FadeStyle.low:
        return '${baseUrl}1507003211169-0a1dd7228f2d?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.mid:
        return '${baseUrl}1472099645785-5658abf4ff4e?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.high:
        return '${baseUrl}1566492031773-4f4e44671d66?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.drop:
        return '${baseUrl}1564564321837-a57b7070ac4f?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.burst:
        return '${baseUrl}1519085360753-af0119f7c6d0?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.skin:
        return '${baseUrl}1507591064344-4c142b684022?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.taper:
        return '${baseUrl}1492562080023-ab3db95c6bd9?w=300&h=400&fit=crop&crop=face';
      case FadeStyle.temple:
        return '${baseUrl}1500648767791-00dcc994a43e?w=300&h=400&fit=crop&crop=face';
    }
  }

  List<Color> _getStyleOverlayColors(FadeStyle style) {
    switch (style) {
      case FadeStyle.low:
        return [Colors.transparent, Colors.brown.withOpacity(0.4)];
      case FadeStyle.mid:
        return [Colors.transparent, Colors.grey.withOpacity(0.5)];
      case FadeStyle.high:
        return [Colors.transparent, Colors.black.withOpacity(0.6)];
      case FadeStyle.drop:
        return [Colors.transparent, Colors.brown.withOpacity(0.5)];
      case FadeStyle.burst:
        return [Colors.transparent, Colors.grey.withOpacity(0.5)];
      case FadeStyle.skin:
        return [Colors.transparent, Colors.brown.withOpacity(0.7)];
      case FadeStyle.taper:
        return [Colors.transparent, Colors.black.withOpacity(0.4)];
      case FadeStyle.temple:
        return [Colors.transparent, Colors.brown.withOpacity(0.4)];
    }
  }
}

class _PresetStylePainter extends CustomPainter {
  final FadeStyle style;

  _PresetStylePainter(this.style);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withOpacity(0.6);

    // Draw style-specific patterns
    switch (style) {
      case FadeStyle.drop:
        _drawDropPattern(canvas, size, paint);
        break;
      case FadeStyle.burst:
        _drawBurstPattern(canvas, size, paint);
        break;
      case FadeStyle.high:
        _drawHighFadePattern(canvas, size, paint);
        break;
      case FadeStyle.skin:
        _drawSkinFadePattern(canvas, size, paint);
        break;
      default:
        _drawStandardPattern(canvas, size, paint);
    }
  }

  void _drawDropPattern(Canvas canvas, Size size, Paint paint) {
    final path = Path();
    path.moveTo(0, size.height * 0.6);
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.8,
      size.width,
      size.height * 0.5,
    );
    canvas.drawPath(path, paint);
  }

  void _drawBurstPattern(Canvas canvas, Size size, Paint paint) {
    final center = Offset(size.width * 0.7, size.height * 0.6);
    for (int i = 0; i < 5; i++) {
      final angle = (i * 36) * (3.14159 / 180);
      final endX = center.dx + (size.width * 0.25) * cos(angle);
      final endY = center.dy + (size.height * 0.25) * sin(angle);
      canvas.drawLine(center, Offset(endX, endY), paint);
    }
  }

  void _drawHighFadePattern(Canvas canvas, Size size, Paint paint) {
    final path = Path();
    path.moveTo(0, size.height * 0.3);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.2,
      size.width,
      size.height * 0.3,
    );
    canvas.drawPath(path, paint);
  }

  void _drawSkinFadePattern(Canvas canvas, Size size, Paint paint) {
    for (int i = 0; i < 4; i++) {
      final y = size.height * (0.5 + i * 0.1);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawStandardPattern(Canvas canvas, Size size, Paint paint) {
    final path = Path();
    path.moveTo(0, size.height * 0.5);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.4,
      size.width,
      size.height * 0.5,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
