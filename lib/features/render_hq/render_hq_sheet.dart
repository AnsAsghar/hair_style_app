import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/api/openapi_client.dart';
import '../preview/preview_controller.dart';
import 'consent_modal.dart';
import 'hq_render_controller.dart';

class RenderHQSheet extends ConsumerWidget {
  const RenderHQSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hqState = ref.watch(hqRenderControllerProvider);
    final hqController = ref.read(hqRenderControllerProvider.notifier);
    final previewState = ref.watch(previewControllerProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            const Text(
              'Render in HQ',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),

            // Quality selector
            if (hqState.status != HQRenderStatus.rendering) ...[
              const Text(
                'Quality',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _QualitySelector(
                selectedQuality: hqState.quality,
                onQualityChanged: hqController.updateQuality,
              ),
              const SizedBox(height: 24),
            ],

            // Progress indicator or action button
            if (hqState.status == HQRenderStatus.rendering) ...[
              _RenderProgress(
                progress: hqState.progress,
                onCancel: hqController.cancel,
              ),
            ] else if (hqState.status == HQRenderStatus.completed) ...[
              _RenderComplete(
                resultUrl: hqState.resultImageUrl,
                fromCache: hqState.fromCache,
                onViewResult: () {
                  Navigator.of(context).pop();
                  context.push('/result');
                },
                onTryAnother: () {
                  hqController.reset();
                },
              ),
            ] else if (hqState.status == HQRenderStatus.error) ...[
              _RenderError(
                error: hqState.error ?? 'Unknown error',
                onRetry: () => _startRender(context, ref, hqState.quality),
              ),
            ] else ...[
              // Idle state - show render button
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: previewState.imagePath != null
                        ? () => _startRender(context, ref, hqState.quality)
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Render now',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      // TODO: Show info about what gets uploaded
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'We upload your photo and a hair-only mask to OpenAI Images Edit API'),
                        ),
                      );
                    },
                    child: const Text('What changes are uploaded?'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _startRender(
      BuildContext context, WidgetRef ref, RenderQuality quality) async {
    await ConsentModal.showConsentModalIfNeeded(context, () async {
      final previewState = ref.read(previewControllerProvider);
      final hqController = ref.read(hqRenderControllerProvider.notifier);

      if (previewState.imagePath != null) {
        // Get image bytes from the preview state
        final imageBytes = previewState.imageBytes;
        if (imageBytes == null) {
          throw Exception(
              'No image data available. Please select an image first.');
        }

        // Create a default hair rect covering the top 60% of the image
        final hairRect = Rect.fromLTWH(0, 0, 512, 300);
        final prompt = 'Professional fade haircut with natural texture';

        await hqController.renderHQ(
          userPhotoBytes: imageBytes,
          prompt: prompt,
          hairRect: hairRect,
        );
      }
    });
  }
}

class _QualitySelector extends StatelessWidget {
  const _QualitySelector({
    required this.selectedQuality,
    required this.onQualityChanged,
  });

  final RenderQuality selectedQuality;
  final ValueChanged<RenderQuality> onQualityChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: RenderQuality.values.map((quality) {
          final isSelected = quality == selectedQuality;
          return Expanded(
            child: GestureDetector(
              onTap: () => onQualityChanged(quality),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color:
                      isSelected ? Theme.of(context).colorScheme.primary : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  quality.name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RenderProgress extends StatelessWidget {
  const _RenderProgress({
    required this.progress,
    required this.onCancel,
  });

  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quality: ${progress < 0.5 ? 'Preparing' : 'Rendering'}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).round()}% complete',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: onCancel,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Theme.of(context).colorScheme.error),
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _RenderComplete extends StatelessWidget {
  const _RenderComplete({
    required this.resultUrl,
    required this.fromCache,
    required this.onViewResult,
    required this.onTryAnother,
  });

  final String? resultUrl;
  final bool fromCache;
  final VoidCallback onViewResult;
  final VoidCallback onTryAnother;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Render complete!',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (fromCache)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'From cache',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: onViewResult,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text('View Result'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: onTryAnother,
          child: const Text('Try another quality'),
        ),
      ],
    );
  }
}

class _RenderError extends StatelessWidget {
  const _RenderError({
    required this.error,
    required this.onRetry,
  });

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.error,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Render failed',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          error,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: onRetry,
          child: const Text('Try again'),
        ),
      ],
    );
  }
}
