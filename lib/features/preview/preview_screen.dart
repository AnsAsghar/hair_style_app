import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/models/style_models.dart';
import '../render_hq/hq_render_controller.dart';
import '../render_hq/render_hq_sheet.dart';
import 'preview_controller.dart';
import 'style_thumbnail_provider.dart';

class PreviewScreen extends ConsumerWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previewState = ref.watch(previewControllerProvider);
    final previewController = ref.read(previewControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview a new hairstyle'),
        actions: [
          IconButton(
            onPressed: () => context.push('/presets'),
            icon: const Icon(Icons.library_books),
            tooltip: 'Browse Presets',
          ),
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      floatingActionButton: FilledButton.tonal(
        onPressed: () => _showControls(context, ref),
        child: const Text('Controls'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _HeroCard(
            previewState: previewState,
            onHQRender: () => _showHQRender(context),
          ),
          const SizedBox(height: 20),
          const Text('Hairstyles',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _ThumbRail(
            currentStyle: previewState.styleSettings.fadeStyle,
            onStyleSelected: previewController.updateFadeStyle,
            userImagePath: previewState.imagePath,
          ),
        ],
      ),
    );
  }

  Future<void> _showControls(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ControlsSheet(ref: ref),
    );
  }

  Future<void> _showHQRender(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const RenderHQSheet(),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.previewState,
    required this.onHQRender,
  });
  final PreviewState previewState;
  final VoidCallback onHQRender;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: previewState.imagePath != null
                ? _buildImage(previewState.imagePath!)
                : Container(color: theme.colorScheme.surfaceVariant),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                color: theme.colorScheme.surface.withOpacity(0.7),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(previewState.styleSettings.fadeStyle.displayName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 18)),
                          const Text('Side',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _startPreviewAnimation(context),
                      icon: const Icon(Icons.play_arrow_rounded, size: 32),
                      tooltip: 'Preview style animation',
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FilledButton.tonal(
                          onPressed: onHQRender,
                          child: const Text('HQ Render'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _saveCurrentPreview(context),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  void _startPreviewAnimation(BuildContext context) {
    // Show a full-screen before/after animation
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, animation, _) => _BeforeAfterAnimation(
          imagePath: previewState.imagePath!,
          styleSettings: previewState.styleSettings,
        ),
        transitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _saveCurrentPreview(BuildContext context) async {
    try {
      if (previewState.imagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No image to save')),
        );
        return;
      }

      // For now, show a success message without actual saving
      // In production, you would implement proper image saving here
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Preview would be saved with ${previewState.styleSettings.fadeStyle.displayName} style'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    }
  }

  Widget _buildImage(String imagePath) {
    if (kIsWeb) {
      // On web, treat the imagePath as a blob URL or data URL
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: const Center(
              child: Icon(Icons.error, color: Colors.red),
            ),
          );
        },
      );
    } else {
      // On mobile platforms, use Image.file
      return Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: const Center(
              child: Icon(Icons.error, color: Colors.red),
            ),
          );
        },
      );
    }
  }
}

class _ThumbRail extends ConsumerStatefulWidget {
  const _ThumbRail({
    required this.currentStyle,
    required this.onStyleSelected,
    this.userImagePath,
  });

  final FadeStyle currentStyle;
  final ValueChanged<FadeStyle> onStyleSelected;
  final String? userImagePath;

  @override
  ConsumerState<_ThumbRail> createState() => _ThumbRailState();
}

class _ThumbRailState extends ConsumerState<_ThumbRail> {
  static const styles = FadeStyle.values;

  @override
  void initState() {
    super.initState();
    // Set user photo bytes when component initializes
    if (widget.userImagePath != null) {
      _updateUserPhoto();
    }
  }

  @override
  void didUpdateWidget(_ThumbRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userImagePath != widget.userImagePath) {
      _updateUserPhoto();
    }
  }

  void _updateUserPhoto() async {
    if (widget.userImagePath == null) return;

    try {
      // Read image file as bytes and update provider
      final file = File(widget.userImagePath!);
      final bytes = await file.readAsBytes();
      print('📸 Loaded user photo: ${bytes.length} bytes');
      ref.read(currentUserPhotoProvider.notifier).state = bytes;
    } catch (e) {
      print('❌ Failed to read user photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final style = styles[index];
          final selected = style == widget.currentStyle;
          return GestureDetector(
            onTap: () => widget.onStyleSelected(style),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: _buildStylePreview(style, context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(style.displayName),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: styles.length,
      ),
    );
  }

  Widget _buildStylePreview(FadeStyle style, BuildContext context) {
    if (widget.userImagePath == null) {
      // Fallback to icon if no user image
      return Container(
        color: Theme.of(context).colorScheme.surfaceVariant,
        child: const Icon(Icons.face, size: 32),
      );
    }

    // Create StyleSettings for this fade style with default values
    final styleSettings = StyleSettings(
      fadeStyle: style,
      height: 60.0, // Default height
      contrast: 50.0, // Default contrast
      smoothness: 0.5, // Default smoothness
      lineup: false, // Default lineup
      emphasiseSide: false, // Default side emphasis
    );

    // Use the AI thumbnail provider to get real AI-generated previews
    return Consumer(
      builder: (context, ref, _) {
        return ref.watch(styleThumbProvider(styleSettings)).when(
          data: (bytes) {
            print(
                '✅ AI thumbnail loaded for ${style.displayName}: ${bytes.length} bytes');
            return ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
              ),
            );
          },
          loading: () {
            print('⏳ Loading AI thumbnail for ${style.displayName}...');
            return Stack(
              fit: StackFit.expand,
              children: [
                _buildImage(widget.userImagePath!),
                Container(
                  color: Colors.black26,
                  child: const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          error: (error, stackTrace) {
            print('❌ AI thumbnail error for ${style.displayName}: $error');
            // Fallback to user's original image on error
            return _buildImage(widget.userImagePath!);
          },
        );
      },
    );
  }

  Widget _buildImage(String imagePath) {
    if (kIsWeb) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: const Icon(Icons.error, size: 16),
          );
        },
      );
    } else {
      return Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: const Icon(Icons.error, size: 16),
          );
        },
      );
    }
  }
}

class _BeforeAfterAnimation extends ConsumerStatefulWidget {
  const _BeforeAfterAnimation({
    required this.imagePath,
    required this.styleSettings,
  });

  final String imagePath;
  final StyleSettings styleSettings;

  @override
  ConsumerState<_BeforeAfterAnimation> createState() =>
      _BeforeAfterAnimationState();
}

class _BeforeAfterAnimationState extends ConsumerState<_BeforeAfterAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  String? _styledImageUrl;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    // Delay to avoid provider mutations during build
    Future.microtask(_loadImages);
  }

  Future<void> _loadImages() async {
    try {
      // Check if we already have a result
      final currentState = ref.read(hqRenderControllerProvider);
      if (currentState.status == HQRenderStatus.completed &&
          currentState.resultImageUrl != null) {
        if (mounted) {
          setState(() {
            _styledImageUrl = currentState.resultImageUrl;
            _isLoading = false;
          });
          _controller.repeat(reverse: true);
        }
        return;
      }

      // Generate styled image using HQ render service
      final hqRenderController = ref.read(hqRenderControllerProvider.notifier);

      // Reset any previous state
      hqRenderController.reset();

      // Get image bytes and style settings from the preview state
      final previewState = ref.read(previewControllerProvider);
      final imageBytes = previewState.imageBytes;
      if (imageBytes == null) {
        throw Exception(
            'No image data available. Please select an image first.');
      }

      print('Starting enhanced preview with ${imageBytes.length} bytes');
      print('Style settings: ${widget.styleSettings.fadeStyle.displayName}');

      // Use the enhanced render method with StyleSettings
      await hqRenderController.renderHqWithSettings(
        userPhotoBytes: imageBytes,
        settings: widget.styleSettings,
        square: true,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Stack(
          children: [
            // Provider listen moved into build to satisfy Riverpod rules
            Consumer(builder: (context, ref, _) {
              ref.listen<HQRenderState>(hqRenderControllerProvider,
                  (previous, next) {
                if (!mounted) return;
                if (next.status == HQRenderStatus.completed &&
                    next.resultImageUrl != null) {
                  setState(() {
                    _styledImageUrl = next.resultImageUrl;
                    _isLoading = false;
                  });
                  _controller.repeat(reverse: true);
                } else if (next.status == HQRenderStatus.error) {
                  setState(() {
                    _error = next.error ?? 'Failed to generate styled image';
                    _isLoading = false;
                  });
                }
              });
              return const SizedBox.shrink();
            }),
            // Close button
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
              ),
            ),

            // Title
            Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Text(
                'Before / After Preview',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
              ),
            ),

            // Image animation
            Center(
              child: _isLoading
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(color: Colors.green),
                        const SizedBox(height: 16),
                        Text(
                          'Generating styled image...',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    )
                  : _error != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                                _error!.contains('CORS')
                                    ? Icons.link
                                    : Icons.error,
                                color: _error!.contains('CORS')
                                    ? Colors.orange
                                    : Colors.red,
                                size: 48),
                            const SizedBox(height: 16),
                            Text(
                              _error!.contains('CORS')
                                  ? 'Image Generated Successfully!'
                                  : 'Failed to generate styled image',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_error!.contains('CORS'))
                              Column(
                                children: [
                                  Text(
                                    '✅ AI Image Generated Successfully!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.green.withOpacity(0.9),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Browser security prevents direct display, but you can access it:',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Show URL copy button if URL is available
                                  if (_error!.contains('URL:'))
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.green),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.link,
                                                  color: Colors.green,
                                                  size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Your Generated Image:',
                                                style: TextStyle(
                                                  color: Colors.green.shade200,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          GestureDetector(
                                            onTap: () {
                                              // Extract URL from error message
                                              final urlStart =
                                                  _error!.indexOf('URL: ') + 5;
                                              final url =
                                                  _error!.substring(urlStart);

                                              // Copy to clipboard
                                              Clipboard.setData(
                                                  ClipboardData(text: url));

                                              // Show feedback
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      '✅ URL copied! Paste in new tab to view your styled image.'),
                                                  backgroundColor: Colors.green,
                                                  duration:
                                                      Duration(seconds: 4),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                      horizontal: 16),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade700,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.copy,
                                                      color: Colors.white,
                                                      size: 18),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    'Copy Image URL',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Tap button above → Paste URL in new browser tab → View your fade!',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.green.shade100,
                                              fontSize: 12,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.blue),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(Icons.info,
                                            color: Colors.blue, size: 18),
                                        const SizedBox(height: 4),
                                        Text(
                                          'For seamless viewing:',
                                          style: TextStyle(
                                            color: Colors.blue.shade200,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '• Run as mobile/desktop app\n• Verify OpenAI organization settings',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.blue.shade100,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                              ),
                          ],
                        )
                      : AnimatedBuilder(
                          animation: _animation,
                          builder: (context, child) {
                            final showAfter = _animation.value > 0.5;

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 300,
                                  height: 400,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: showAfter && _styledImageUrl != null
                                        ? Image.network(
                                            _styledImageUrl!,
                                            fit: BoxFit.cover,
                                            gaplessPlayback: true,
                                            filterQuality: FilterQuality.high,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    _buildFallbackAfterImage(),
                                          )
                                        : _buildBeforeImage(),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: showAfter
                                        ? Colors.green
                                        : Colors.grey.shade700,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    showAfter
                                        ? 'AFTER: ${widget.styleSettings.fadeStyle.displayName} Fade'
                                        : 'BEFORE: Original',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
            ),

            // Instructions
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Text(
                _isLoading
                    ? 'Generating your styled preview...'
                    : _error != null
                        ? 'Tap anywhere to close'
                        : 'Watch the automatic before/after animation\nTap anywhere to close',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeforeImage() {
    if (kIsWeb) {
      return Image.network(
        widget.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade800,
          child: const Icon(Icons.person, size: 64, color: Colors.white54),
        ),
      );
    } else {
      return Image.file(
        File(widget.imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade800,
          child: const Icon(Icons.person, size: 64, color: Colors.white54),
        ),
      );
    }
  }

  Widget _buildFallbackAfterImage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildBeforeImage(),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _getStyleOverlayColors(widget.styleSettings.fadeStyle),
            ),
          ),
        ),
      ],
    );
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

class _ControlsSheet extends ConsumerStatefulWidget {
  const _ControlsSheet({required this.ref});
  final WidgetRef ref;

  @override
  ConsumerState<_ControlsSheet> createState() => _ControlsSheetState();
}

class _ControlsSheetState extends ConsumerState<_ControlsSheet> {
  @override
  Widget build(BuildContext context) {
    final previewState = ref.watch(previewControllerProvider);
    final previewController = ref.read(previewControllerProvider.notifier);
    final settings = previewState.styleSettings;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Controls',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                ),
                Text('Mid Fade · #0→#2 · 60%'),
              ],
            ),
            const SizedBox(height: 12),
            _sliderRow(context, 'Height', 'Adjust how high the fade climbs',
                settings.height, 0, 100, previewController.updateHeight),
            _sliderRow(
                context,
                'Contrast',
                'Increase contrast between clipper guard steps',
                settings.contrast,
                0,
                100,
                previewController.updateContrast),
            _sliderRow(context, 'Smoothness', 'Blend between guard steps',
                settings.smoothness, 0, 1, previewController.updateSmoothness,
                divisions: 100),
            SwitchListTile(
              value: settings.lineup,
              onChanged: previewController.updateLineup,
              title: const Text('Line-up (sharp edges)'),
              subtitle: const Text('Defines a sharper hairline/edges'),
            ),
            SwitchListTile(
              value: settings.emphasiseSide,
              onChanged: previewController.updateEmphasiseSide,
              title: const Text('Emphasise side fade'),
              subtitle: const Text('Boost the side fade visibility'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(
                    onPressed: previewController.resetSettings,
                    child: const Text('Reset')),
                const Spacer(),
                FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Apply')),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _sliderRow(
    BuildContext context,
    String title,
    String subtitle,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    int? divisions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600))),
            Text(_format(value, max),
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(.7))),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions ?? 100,
          onChanged: onChanged,
        ),
      ],
    );
  }

  String _format(double v, double max) {
    if (max == 1) return v.toStringAsFixed(2);
    return '${v.round()}${max == 100 ? '%' : ''}';
  }
}
