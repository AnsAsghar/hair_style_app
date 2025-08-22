import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../config/env_config.dart';

class OpenAIImagesService {
  OpenAIImagesService(this._dio);
  final Dio _dio;

  Future<Uint8List> editHair({
    required Uint8List imagePng,
    required Uint8List maskPng,
    required String prompt,
    required String model, // 'gpt-image-1' or 'dall-e-2'
    String? size, // e.g. '1024x1024', '1792x1024', '2048x2048'
  }) async {
    print('🎨 Starting hair edit with model: $model, size: $size');
    print('📝 Prompt: $prompt');

    final formData = <String, dynamic>{
      'model': model,
      'prompt': prompt,
      'image': MultipartFile.fromBytes(
        imagePng,
        filename: 'image.png',
        contentType: DioMediaType('image', 'png'),
      ),
      'mask': MultipartFile.fromBytes(
        maskPng,
        filename: 'mask.png',
        contentType: DioMediaType('image', 'png'),
      ),
    };

    // Add size parameter if provided
    if (size != null) {
      formData['size'] = size;
    }

    // CRITICAL: Only dall-e-2 accepts response_format parameter
    // gpt-image-1 doesn't support it and will return 400 error
    if (model == 'dall-e-2') {
      formData['response_format'] = 'b64_json';
      print('✅ Added response_format=b64_json for dall-e-2');
    } else {
      print('✅ Omitting response_format for $model (not supported)');
    }

    final form = FormData.fromMap(formData);

    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        'https://api.openai.com/v1/images/edits',
        data: form,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${EnvConfig.openAiApiKey}',
            'Accept': 'application/json',
          },
          responseType: ResponseType.json,
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 3),
        ),
      );

      final data = resp.data!['data'][0] as Map<String, dynamic>;
      print('📦 OpenAI response keys: ${data.keys.toList()}');

      // Always prefer base64 to avoid CORS issues
      final b64 = data['b64_json'] as String?;
      if (b64 != null) {
        print('✅ Received base64 response: ${b64.length} characters');
        final bytes = base64Decode(b64);
        print('✅ Decoded to ${bytes.length} bytes');
        return bytes;
      }

      // If base64 not available and we're not forcing base64-only
      if (!EnvConfig.forceBase64) {
        final url = data['url'] as String?;
        if (url != null) {
          print('⚠️ Falling back to URL fetch: $url');
          final bytesResp = await _dio.get<List<int>>(
            url,
            options: Options(responseType: ResponseType.bytes),
          );
          return Uint8List.fromList(bytesResp.data!);
        }
      }

      throw Exception(
          'No base64 image returned by Images API. Response: $data');
    } catch (e) {
      print('❌ OpenAI Images API error: $e');
      rethrow;
    }
  }
}
