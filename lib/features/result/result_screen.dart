import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../render_hq/hq_render_controller.dart';
import '../preview/preview_controller.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  double _scrubberValue = 0.5; // 0 = before, 1 = after
  bool _showWatermark = false;

  @override
  Widget build(BuildContext context) {
    final hqState = ref.watch(hqRenderControllerProvider);
    final previewState = ref.watch(previewControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HQ Result'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Before/After scrubber view
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // Background (Before image)
                    if (previewState.imagePath != null)
                      Positioned.fill(
                        child: _buildImage(previewState.imagePath!),
                      ),

                    // Foreground (After image) with clip
                    if (hqState.resultImageUrl != null)
                      Positioned.fill(
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: _scrubberValue,
                            child: Image.network(
                              hqState.resultImageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                    child: CircularProgressIndicator());
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .errorContainer,
                                  child: const Center(
                                    child: Icon(Icons.error, size: 48),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                    // Scrubber line
                    Positioned(
                      left:
                          (_scrubberValue * MediaQuery.of(context).size.width) -
                              40,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 2,
                        color: Colors.white,
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.drag_handle,
                              color: Colors.black,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Labels
                    const Positioned(
                      top: 16,
                      left: 16,
                      child: Text(
                        'BEFORE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                        ),
                      ),
                    ),
                    const Positioned(
                      top: 16,
                      right: 16,
                      child: Text(
                        'AFTER',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                        ),
                      ),
                    ),

                    // Scrubber gesture detector
                    Positioned.fill(
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          final RenderBox box =
                              context.findRenderObject() as RenderBox;
                          final localPosition =
                              box.globalToLocal(details.globalPosition);
                          final value = (localPosition.dx / box.size.width)
                              .clamp(0.0, 1.0);
                          setState(() => _scrubberValue = value);
                        },
                        onTapDown: (details) {
                          final RenderBox box =
                              context.findRenderObject() as RenderBox;
                          final localPosition =
                              box.globalToLocal(details.globalPosition);
                          final value = (localPosition.dx / box.size.width)
                              .clamp(0.0, 1.0);
                          setState(() => _scrubberValue = value);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Feedback row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Looks good?'),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Thank you for your feedback!')),
                    );
                  },
                  icon: const Icon(Icons.thumb_up_outlined),
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Thank you for your feedback!')),
                    );
                  },
                  icon: const Icon(Icons.thumb_down_outlined),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Watermark'),
                  subtitle: const Text('Add app watermark to saved image'),
                  value: _showWatermark,
                  onChanged: (value) => setState(() => _showWatermark = value),
                ),
                const SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _shareResult(),
                        child: const Text('Share'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _saveResult(),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push('/barber-card'),
                        child: const Text('Barber Card'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Try another'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _shareResult() {
    final hqState = ref.read(hqRenderControllerProvider);
    if (hqState.resultImageUrl != null) {
      Share.share(
        'Check out my new hairstyle preview!',
        subject: 'Hair Style Preview',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Sharing functionality would be implemented here')),
      );
    }
  }

  void _saveResult() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_showWatermark
            ? 'Result saved with watermark'
            : 'Result saved without watermark'),
      ),
    );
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
