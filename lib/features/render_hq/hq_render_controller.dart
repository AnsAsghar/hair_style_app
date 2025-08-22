import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;

import '../../core/api/api_providers.dart';
import '../../core/api/openai_images_service.dart';
import '../../core/config/env_config.dart';
import '../../core/models/style_models.dart';
import '../../core/utils/mask_builder.dart';
import '../../core/vision/face_detection_service.dart';
import '../../core/hair/prompt_builder.dart';

// Add the missing state management classes
enum HQRenderStatus { idle, rendering, completed, error }

class HQRenderState {
  const HQRenderState({
    this.status = HQRenderStatus.idle,
    this.progress = 0.0,
    this.resultImageUrl,
    this.error,
    this.quality = RenderQuality.standard,
    this.fromCache = false,
  });

  final HQRenderStatus status;
  final double progress;
  final String? resultImageUrl;
  final String? error;
  final RenderQuality quality;
  final bool fromCache;

  HQRenderState copyWith({
    HQRenderStatus? status,
    double? progress,
    String? resultImageUrl,
    String? error,
    RenderQuality? quality,
    bool? fromCache,
  }) {
    return HQRenderState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      resultImageUrl: resultImageUrl ?? this.resultImageUrl,
      error: error ?? this.error,
      quality: quality ?? this.quality,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}

enum RenderQuality { standard, high }

class HqRenderController extends StateNotifier<HQRenderState> {
  HqRenderController({
    required this.dio,
    required this.openAiApiKey,
  }) : super(const HQRenderState()) {
    _imagesService = OpenAIImagesService(dio);
  }

  final Dio dio;
  final String openAiApiKey;
  late final OpenAIImagesService _imagesService;

  /// Public entry point used by the HQ sheet.
  Future<void> renderHq({
    required Uint8List userPhotoBytes,
    required String prompt, // describe haircut
    required ui.Rect hairRect, // where to edit
  }) async {
    // For backward compatibility, convert to StyleSettings
    final defaultSettings = StyleSettings(
      fadeStyle: FadeStyle.mid,
      height: 60.0,
      contrast: 70.0,
      smoothness: 0.5,
      lineup: false,
      emphasiseSide: false,
    );

    return renderHqWithSettings(
      userPhotoBytes: userPhotoBytes,
      settings: defaultSettings,
      square: true,
    );
  }

  /// Enhanced render method with StyleSettings for professional results
  Future<void> renderHqWithSettings({
    required Uint8List userPhotoBytes,
    required StyleSettings settings,
    bool square = true,
  }) async {
    print('🚀 Starting HQ render with ${userPhotoBytes.length} bytes');
    print(
        '⚙️ Settings: ${settings.fadeStyle.displayName}, height: ${settings.height}%, contrast: ${settings.contrast}%');

    state = state.copyWith(
      status: HQRenderStatus.rendering,
      progress: 0.0,
      error: null,
      quality: RenderQuality.high,
    );

    try {
      // 1) Check organization verification and choose model
      final useGptImage1 = EnvConfig.orgVerified;
      final model = useGptImage1 ? 'gpt-image-1' : 'dall-e-2';

      if (!useGptImage1) {
        print(
            '⚠️ Organization not verified - using dall-e-2 (preview quality)');
        print('💡 To unlock gpt-image-1 (HQ): verify your OpenAI organization');

        // Update state with preview quality message
        state = state.copyWith(
          progress: 0.1,
          quality: RenderQuality.standard,
        );
      } else {
        print('✅ Using gpt-image-1 (HQ model)');
        state = state.copyWith(
          progress: 0.1,
          quality: RenderQuality.high,
        );
      }

      // 2) Prepare high-quality assets
      print('🖼️ Preparing image assets...');
      final targetSize = useGptImage1 ? (square ? 2048 : 1792) : 1024;
      final imagePngRgba =
          await _ensureSquareRgbaPng(userPhotoBytes, targetSize);
      print(
          '✅ Image prepared: ${imagePngRgba.length} bytes, size: ${targetSize}x${targetSize}');

      // Update progress
      state = state.copyWith(progress: 0.2);

      // 3) Detect face for scalp-only masking
      print('👤 Detecting face for scalp-only masking...');
      final faceRect = await FaceDetectionService.detectFaceRect(imagePngRgba);

      // 4) Generate face-aware scalp-only mask
      print('🎭 Generating face-aware scalp mask...');
      final maskBytes = await MaskBuilder.buildHairRegionMask(
        width: targetSize,
        height: targetSize,
        settings: settings,
        faceRect: faceRect == null
            ? null
            : ui.Rect.fromLTWH(
                faceRect.left, faceRect.top, faceRect.width, faceRect.height),
      );
      print('✅ Scalp-only mask generated: ${maskBytes.length} bytes');

      // Update progress
      state = state.copyWith(progress: 0.4);

      // 5) Build style-specific professional prompt
      final professionalPrompt = PromptBuilder.forStyle(settings);
      print('📝 Style-specific prompt: $professionalPrompt');

      // 6) Choose optimal size for model
      final size =
          useGptImage1 ? (square ? '2048x2048' : '1792x1024') : '1024x1024';

      // Update progress
      state = state.copyWith(progress: 0.6);

      // 7) Call OpenAI Images API
      print('🎨 Calling OpenAI Images API...');
      final resultBytes = await _imagesService.editHair(
        imagePng: imagePngRgba,
        maskPng: maskBytes,
        prompt: professionalPrompt,
        model: model,
        size: size,
      );

      print('✅ API call successful: ${resultBytes.length} bytes');

      // Update progress
      state = state.copyWith(progress: 0.9);

      // 7) Convert to data URL for UI display
      final base64Result = base64Encode(resultBytes);
      final resultUrl = 'data:image/png;base64,$base64Result';

      print('🎉 HQ render completed successfully!');
      print('📊 Final image size: ${resultBytes.length} bytes');

      state = state.copyWith(
        status: HQRenderStatus.completed,
        progress: 1.0,
        resultImageUrl: resultUrl,
        fromCache: false,
      );
    } catch (e) {
      print('❌ Render failed with error: $e');

      // Handle organization verification errors specifically
      if (e.toString().contains('organization must be verified')) {
        state = state.copyWith(
          status: HQRenderStatus.error,
          error:
              'Organization verification required for HQ model. Please verify your OpenAI organization at https://platform.openai.com/settings/organization/general',
        );
      } else {
        state = state.copyWith(
          status: HQRenderStatus.error,
          error: e.toString(),
        );
      }
    }
  }

  // Add missing methods for UI compatibility
  void reset() {
    state = const HQRenderState();
  }

  void updateQuality(RenderQuality quality) {
    state = state.copyWith(quality: quality);
  }

  void cancel() {
    if (state.status == HQRenderStatus.rendering) {
      state = state.copyWith(
          status: HQRenderStatus.idle, error: 'Cancelled by user');
    }
  }

  // Legacy method name for compatibility
  Future<void> renderHQ({
    required Uint8List userPhotoBytes,
    required String prompt,
    required ui.Rect hairRect,
  }) {
    return renderHq(
      userPhotoBytes: userPhotoBytes,
      prompt: prompt,
      hairRect: hairRect,
    );
  }

  /// Same call can be used for fast previews (use size: '512x512').
  Future<Uint8List> renderPreview({
    required Uint8List userPhotoBytes,
    required String prompt,
    required ui.Rect hairRect,
  }) async {
    print(
        'Starting preview render with ${userPhotoBytes.length} bytes, prompt: $prompt');

    final imagePngRgba = await _ensureSquareRgbaPng(userPhotoBytes, 512);
    print('Preview image prepared: ${imagePngRgba.length} bytes');

    final maskPngRgba = _buildTransparentHairMask(
      baseImage: imagePngRgba,
      hairRect: hairRect,
    );
    print('Preview mask prepared: ${maskPngRgba.length} bytes');

    // Use the prompt as-is (PromptBuilder already creates enhanced prompts)
    final enhancedPrompt = prompt;
    print('Using preview prompt: $enhancedPrompt');

    try {
      print('Calling OpenAI for preview with gpt-image-1...');
      final result = await _imagesEdits(
        model: 'gpt-image-1',
        imagePngRgba: imagePngRgba,
        maskPngRgba: maskPngRgba,
        prompt: enhancedPrompt,
        size: '512x512',
      );
      print('Preview successful: ${result.length} bytes');
      return result;
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?['message'] as String?)
          : null;
      final needsOrg = e.response?.statusCode == 403 &&
          (msg?.contains('must be verified') ?? false);

      if (needsOrg) {
        print(
            'Organization verification required for preview, falling back to dall-e-2...');
        final result = await _imagesEdits(
          model: 'dall-e-2',
          imagePngRgba: imagePngRgba,
          maskPngRgba: maskPngRgba,
          prompt: enhancedPrompt,
          size: '512x512',
        );
        print('Preview with dall-e-2 successful: ${result.length} bytes');
        return result;
      }
      rethrow;
    }
  }

  // ---- OpenAI call (multipart, no response_format!) ------------------------

  Future<Uint8List> _imagesEdits({
    required String model,
    required Uint8List imagePngRgba,
    required Uint8List maskPngRgba,
    required String prompt,
    required String size, // '512x512' or '1024x1024'
  }) async {
    // Always try base64 format first to avoid CORS issues
    try {
      print('Attempting base64 format for model: $model');
      return await _makeImageRequest(
        model: model,
        imagePngRgba: imagePngRgba,
        maskPngRgba: maskPngRgba,
        prompt: prompt,
        size: size,
        useBase64: true,
      );
    } catch (e) {
      print('Base64 request failed: $e');
      // Check if it's a parameter error (dall-e-2 doesn't support response_format)
      if (e.toString().contains('unknown parameter') ||
          e.toString().contains('response_format') ||
          e.toString().contains('400')) {
        print(
            'Model $model does not support base64 format, trying URL format...');
        return await _makeImageRequest(
          model: model,
          imagePngRgba: imagePngRgba,
          maskPngRgba: maskPngRgba,
          prompt: prompt,
          size: size,
          useBase64: false,
        );
      }
      rethrow;
    }
  }

  Future<Uint8List> _makeImageRequest({
    required String model,
    required Uint8List imagePngRgba,
    required Uint8List maskPngRgba,
    required String prompt,
    required String size,
    required bool useBase64,
  }) async {
    final formData = <String, dynamic>{
      'model': model,
      'prompt': prompt,
      'size': size,
      'image': MultipartFile.fromBytes(
        imagePngRgba,
        filename: 'image.png',
        contentType: DioMediaType('image', 'png'),
      ),
      'mask': MultipartFile.fromBytes(
        maskPngRgba,
        filename: 'mask.png',
        contentType: DioMediaType('image', 'png'),
      ),
    };

    // Add response_format for base64 requests to avoid CORS issues
    if (useBase64) {
      formData['response_format'] = 'b64_json';
    }

    final form = FormData.fromMap(formData);

    final resp = await dio.post<Map<String, dynamic>>(
      'https://api.openai.com/v1/images/edits',
      data: form,
      options: Options(
        headers: {
          'Authorization': 'Bearer $openAiApiKey',
          // DO NOT set Content-Type here; Dio sets proper multipart boundary.
        },
        responseType: ResponseType.json,
        sendTimeout: const Duration(minutes: 1),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );

    final data = resp.data as Map<String, dynamic>;
    if (data['data'] is List && (data['data'] as List).isNotEmpty) {
      final first = (data['data'] as List).first as Map<String, dynamic>;
      print('OpenAI response data keys: ${first.keys.toList()}');

      // OpenAI may return either b64_json or url
      if (first['b64_json'] != null) {
        print('Received base64 response');
        return base64Decode(first['b64_json'] as String);
      }

      if (first['url'] != null) {
        print('Received URL response, attempting to fetch: ${first['url']}');
        return await _fetchImageFromUrl(first['url'] as String);
      }
    }
    throw StateError('OpenAI Images response did not contain image data');
  }

  /// Fetches image from URL with CORS handling for web platforms
  Future<Uint8List> _fetchImageFromUrl(String url) async {
    try {
      // Try a CORS proxy first for web browsers
      if (kIsWeb) {
        print('Attempting CORS proxy for web browser...');
        try {
          final proxyUrl = 'https://cors-anywhere.herokuapp.com/$url';
          final imgResp = await dio.get<List<int>>(
            proxyUrl,
            options: Options(
              responseType: ResponseType.bytes,
              headers: {
                'X-Requested-With': 'XMLHttpRequest',
                'User-Agent':
                    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
              },
              sendTimeout: const Duration(minutes: 2),
              receiveTimeout: const Duration(minutes: 3),
            ),
          );
          print(
              'Successfully fetched image via CORS proxy: ${imgResp.data?.length} bytes');
          return Uint8List.fromList(imgResp.data!);
        } catch (proxyError) {
          print('CORS proxy failed: $proxyError');
          // Continue to direct fetch attempt
        }
      }

      // Try direct fetch
      final imgResp = await dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          },
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 3),
        ),
      );
      print(
          'Successfully fetched image from URL: ${imgResp.data?.length} bytes');
      return Uint8List.fromList(imgResp.data!);
    } catch (e) {
      print('Failed to fetch image from URL: $e');

      // If URL fetch fails on web due to CORS, try to handle gracefully
      if (e.toString().contains('XMLHttpRequest') ||
          e.toString().contains('CORS') ||
          e.toString().contains('connection error')) {
        // For web browsers, store the URL for UI to handle directly
        if (kIsWeb) {
          print('==========================================');
          print('✅ AI IMAGE GENERATED SUCCESSFULLY!');
          print('📸 Your styled image URL: $url');
          print('💡 Copy the URL above to view your image');
          print('==========================================');

          // Store the URL in state for the UI to display directly
          state = state.copyWith(
            status: HQRenderStatus.completed,
            resultImageUrl: url, // Store the direct URL
            progress: 1.0,
          );

          // Instead of placeholder, throw a descriptive exception with the URL
          throw Exception(
              'CORS_SUCCESS: Image generated successfully! URL: $url');
        }

        throw Exception(
            'CORS error: Cannot fetch generated image due to browser security restrictions. '
            'The image was generated successfully but cannot be displayed in web browser. '
            'Try running on mobile/desktop or use a different OpenAI API key with verified organization.');
      }
      rethrow;
    }
  }

  // ---- Image utilities -----------------------------------------------------

  /// Ensures a square RGBA PNG under ~4MB (resizes down if needed).
  Future<Uint8List> _ensureSquareRgbaPng(Uint8List bytes, int target) async {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw ArgumentError('Could not decode input image.');
    }

    // CRITICAL: Force conversion to RGBA format first
    // Convert any RGB/other format to RGBA before processing
    final rgbaSource = img.Image(
      width: decoded.width,
      height: decoded.height,
      numChannels: 4, // Force RGBA
    );

    // Copy pixels while ensuring RGBA format
    for (int y = 0; y < decoded.height; y++) {
      for (int x = 0; x < decoded.width; x++) {
        final pixel = decoded.getPixel(x, y);
        // Extract RGB values and set alpha to 255 (opaque)
        final r = pixel.r;
        final g = pixel.g;
        final b = pixel.b;
        final a = pixel.a; // Use existing alpha or default to 255
        rgbaSource.setPixel(
            x, y, img.ColorRgba8(r.toInt(), g.toInt(), b.toInt(), a.toInt()));
      }
    }

    // Make square by letterboxing to avoid distortion.
    final maxSide = rgbaSource.width > rgbaSource.height
        ? rgbaSource.width
        : rgbaSource.height;
    final canvas = img.Image(
        width: maxSide, height: maxSide, numChannels: 4); // Force RGBA
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 255)); // opaque black bg
    final offsetX = ((maxSide - rgbaSource.width) / 2).floor();
    final offsetY = ((maxSide - rgbaSource.height) / 2).floor();
    img.compositeImage(canvas, rgbaSource, dstX: offsetX, dstY: offsetY);

    final resized = img.copyResize(canvas,
        width: target, height: target, interpolation: img.Interpolation.cubic);

    // Ensure the final image is in RGBA format with alpha channel preserved
    final finalImage =
        img.Image(width: resized.width, height: resized.height, numChannels: 4);
    for (int y = 0; y < resized.height; y++) {
      for (int x = 0; x < resized.width; x++) {
        final pixel = resized.getPixel(x, y);
        // Force alpha to ensure PNG keeps alpha channel
        int alpha = pixel.a.toInt();
        // Add subtle alpha variation to corners to force RGBA format
        if ((x == 0 || x == resized.width - 1) &&
            (y == 0 || y == resized.height - 1)) {
          alpha = 254; // Slightly transparent corners
        }
        finalImage.setPixel(
            x,
            y,
            img.ColorRgba8(
                pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt(), alpha));
      }
    }

    // Force PNG to keep alpha channel (prevent optimization to RGB)
    final pngBytes = img.encodePng(finalImage);
    print(
        '🔍 Final image format check: ${finalImage.numChannels} channels, PNG size: ${pngBytes.length}');
    return Uint8List.fromList(pngBytes);
  }

  /// Creates a mask with transparent area over hairRect.
  /// Uses sophisticated masking for better fade transitions.
  Uint8List _buildTransparentHairMask({
    required Uint8List baseImage,
    required ui.Rect hairRect,
  }) {
    final base = img.decodePng(baseImage)!; // already 512 or 1024 square RGBA
    // Ensure mask is created with RGBA format
    final mask =
        img.Image(width: base.width, height: base.height, numChannels: 4);

    // Fill opaque white (RGBA: 255, 255, 255, 255)
    img.fill(mask, color: img.ColorRgba8(255, 255, 255, 255));

    // Create a more sophisticated hair mask with soft edges for better blending
    final left = hairRect.left.clamp(0, base.width.toDouble()).toInt();
    final top = hairRect.top.clamp(0, base.height.toDouble()).toInt();
    final right = hairRect.right.clamp(0, base.width.toDouble()).toInt();
    final bottom = hairRect.bottom.clamp(0, base.height.toDouble()).toInt();

    // Create the main transparent region
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        // Transparent pixel: black with alpha=0 (RGBA: 0, 0, 0, 0)
        mask.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0));
      }
    }

    // Add soft feathering around the edges for smoother blending
    final featherSize = 5; // pixels
    for (var y = (top - featherSize).clamp(0, base.height);
        y < (bottom + featherSize).clamp(0, base.height);
        y++) {
      for (var x = (left - featherSize).clamp(0, base.width);
          x < (right + featherSize).clamp(0, base.width);
          x++) {
        // Calculate distance from the main rect
        final distanceToRect =
            _distanceToRect(x.toDouble(), y.toDouble(), hairRect);
        if (distanceToRect <= featherSize && distanceToRect > 0) {
          // Create gradient alpha based on distance (closer = more transparent)
          final alpha =
              ((distanceToRect / featherSize) * 255).clamp(0, 255).toInt();
          mask.setPixel(x, y, img.ColorRgba8(255, 255, 255, alpha));
        }
      }
    }

    // Ensure the final mask is properly encoded as RGBA PNG
    return Uint8List.fromList(img.encodePng(mask));
  }

  /// Helper method to calculate distance from a point to a rectangle
  double _distanceToRect(double x, double y, ui.Rect rect) {
    if (x >= rect.left &&
        x <= rect.right &&
        y >= rect.top &&
        y <= rect.bottom) {
      return 0; // Inside the rectangle
    }

    final dx = (x < rect.left)
        ? rect.left - x
        : (x > rect.right)
            ? x - rect.right
            : 0;
    final dy = (y < rect.top)
        ? rect.top - y
        : (y > rect.bottom)
            ? y - rect.bottom
            : 0;

    return math.sqrt(dx * dx + dy * dy);
  }
}

final hqRenderControllerProvider =
    StateNotifierProvider<HqRenderController, HQRenderState>((ref) {
  final dio = ref.watch(dioProvider);
  return HqRenderController(dio: dio, openAiApiKey: EnvConfig.openAiApiKey);
});
