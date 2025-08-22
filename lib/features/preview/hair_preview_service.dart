import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/api/api_providers.dart';
import '../../core/api/openai_images_service.dart';
import '../../core/config/env_config.dart';
import '../../core/models/style_models.dart';
import '../../core/utils/mask_builder.dart';
import '../../core/vision/face_detection_service.dart';
import '../../core/hair/prompt_builder.dart';

class HairPreviewService {
  HairPreviewService({required Dio dio, required String openAiApiKey})
      : _images = OpenAIImagesService(dio);

  final OpenAIImagesService _images;

  /// Generate AI-edited preview for a specific style using face detection and scalp-only masking
  Future<Uint8List> previewForStyle(
      Uint8List srcSquarePng, StyleSettings s) async {
    print('🎨 Generating style preview for ${s.fadeStyle.displayName}...');

    // Detect face for scalp-only masking
    final face = await FaceDetectionService.detectFaceRect(srcSquarePng);

    // Choose size based on organization verification
    final size = EnvConfig.orgVerified ? '1024x1024' : '512x512';
    final targetSize = size.startsWith('1024') ? 1024 : 512;

    // Generate face-aware scalp-only mask
    final mask = await MaskBuilder.buildHairRegionMask(
      width: targetSize,
      height: targetSize,
      settings: s,
      faceRect: face == null
          ? null
          : ui.Rect.fromLTWH(face.left, face.top, face.width, face.height),
    );

    // Generate style-specific prompt
    final prompt = PromptBuilder.forStyle(s);

    print(
        '📊 Preview params - Model: ${EnvConfig.orgVerified ? 'gpt-image-1' : 'dall-e-2'}, Size: $size');

    return _images.editHair(
      imagePng: srcSquarePng,
      maskPng: mask,
      prompt: prompt,
      model: EnvConfig.orgVerified ? 'gpt-image-1' : 'dall-e-2',
      size: size,
    );
  }

  /// Fast AI preview (512×512). Returns the edited image bytes (PNG).
  @Deprecated('Use previewForStyle instead')
  Future<Uint8List> generatePreview({
    required Uint8List userPhotoBytes,
    required String prompt,
    required ui.Rect hairRect,
  }) async {
    // Use the new approach with default settings
    final defaultSettings = StyleSettings(
      fadeStyle: FadeStyle.mid,
      height: 60.0,
      contrast: 50.0,
      smoothness: 0.5,
      lineup: false,
      emphasiseSide: false,
    );

    return previewForStyle(userPhotoBytes, defaultSettings);
  }

  /// HQ render using the new face-aware approach
  Future<Uint8List?> generateHq({
    required Uint8List userPhotoBytes,
    required String prompt,
    required ui.Rect hairRect,
  }) async {
    try {
      // Use the new approach with default settings for HQ
      final defaultSettings = StyleSettings(
        fadeStyle: FadeStyle.mid,
        height: 60.0,
        contrast: 50.0,
        smoothness: 0.5,
        lineup: false,
        emphasiseSide: false,
      );

      return await previewForStyle(userPhotoBytes, defaultSettings);
    } catch (e) {
      print('❌ HQ generation error: $e');
      return null;
    }
  }

  /// Generate preview bytes for a specific style
  Future<Uint8List?> generatePreviewBytes({
    required Uint8List originalPng,
    required FadeStyle fadeStyle,
  }) async {
    try {
      // Create StyleSettings from FadeStyle
      final settings = StyleSettings(
        fadeStyle: fadeStyle,
        height: 60.0,
        contrast: 50.0,
        smoothness: 0.5,
        lineup: false,
        emphasiseSide: false,
      );

      return await previewForStyle(originalPng, settings);
    } catch (e) {
      print('❌ Preview generation error for ${fadeStyle.displayName}: $e');
      return null;
    }
  }

  /// Generate multiple previews (legacy method)
  Future<Map<FadeStyle, Uint8List?>> generatePreviews({
    required String imagePath,
    required List<FadeStyle> styles,
  }) async {
    // For now, return empty map - this will be replaced by AI-based previews
    return <FadeStyle, Uint8List?>{};
  }
}

final hairPreviewServiceProvider = Provider<HairPreviewService>((ref) {
  final dio = ref.watch(dioProvider);
  return HairPreviewService(dio: dio, openAiApiKey: EnvConfig.openAiApiKey);
});
