import 'dart:typed_data';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../core/models/style_models.dart';
import 'hair_preview_service.dart';

/// Provider for AI-generated style thumbnails
/// Returns the actual AI-edited bytes for each style
final styleThumbProvider =
    FutureProvider.family<Uint8List, StyleSettings>((ref, styleSettings) async {
  final previewService = ref.read(hairPreviewServiceProvider);

  // Get the current user photo bytes (already loaded by preview screen)
  final userPhotoBytes = ref.read(currentUserPhotoProvider);

  if (userPhotoBytes == null) {
    print(
        '❌ No user photo bytes available for ${styleSettings.fadeStyle.displayName}');
    throw Exception(
        'No user photo available - please capture or select an image first');
  }

  print(
      '🎨 Generating AI thumbnail for ${styleSettings.fadeStyle.displayName} with ${userPhotoBytes.length} bytes');

  // Generate real AI preview for this style
  return previewService.previewForStyle(userPhotoBytes, styleSettings);
});

/// Provider for current user photo bytes (derived from preview state)
final currentUserPhotoProvider = StateProvider<Uint8List?>((ref) => null);

/// Provider for generating thumbnails for all fade styles with current settings
final allStyleThumbsProvider =
    FutureProvider<Map<FadeStyle, Uint8List>>((ref) async {
  final previewService = ref.read(hairPreviewServiceProvider);
  final userPhotoBytes = ref.read(currentUserPhotoProvider);

  if (userPhotoBytes == null) {
    return {};
  }

  final results = <FadeStyle, Uint8List>{};

  // Generate thumbnail for each fade style
  for (final fadeStyle in FadeStyle.values) {
    try {
      final settings = StyleSettings(
        fadeStyle: fadeStyle,
        height: 60.0, // Default height
        contrast: 50.0, // Default contrast
        smoothness: 0.5, // Default smoothness
        lineup: false, // Default lineup
        emphasiseSide: false, // Default side emphasis
      );

      final thumbnail =
          await previewService.previewForStyle(userPhotoBytes, settings);
      results[fadeStyle] = thumbnail;
    } catch (e) {
      print('❌ Failed to generate thumbnail for ${fadeStyle.displayName}: $e');
      // Continue with other styles even if one fails
    }
  }

  return results;
});
