import 'dart:convert';
import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/api/api_providers.dart';
import '../../core/config/env_config.dart';
import '../../core/models/style_models.dart';

class BarberCardData {
  const BarberCardData({
    required this.guardStart,
    required this.guardEnd,
    required this.heightLabel,
    required this.summary,
    required this.instructions,
  });

  final String guardStart;
  final String guardEnd;
  final String heightLabel;
  final String summary;
  final String instructions;

  BarberCardData copyWith({
    String? guardStart,
    String? guardEnd,
    String? heightLabel,
    String? summary,
    String? instructions,
  }) {
    return BarberCardData(
      guardStart: guardStart ?? this.guardStart,
      guardEnd: guardEnd ?? this.guardEnd,
      heightLabel: heightLabel ?? this.heightLabel,
      summary: summary ?? this.summary,
      instructions: instructions ?? this.instructions,
    );
  }
}

enum BarberCardStatus {
  idle,
  generating,
  completed,
  error,
}

class BarberCardState {
  const BarberCardState({
    this.status = BarberCardStatus.idle,
    this.data,
    this.error,
  });

  final BarberCardStatus status;
  final BarberCardData? data;
  final String? error;

  BarberCardState copyWith({
    BarberCardStatus? status,
    BarberCardData? data,
    String? error,
  }) {
    return BarberCardState(
      status: status ?? this.status,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class BarberCardController extends StateNotifier<BarberCardState> {
  BarberCardController(this._dio) : super(const BarberCardState());

  final Dio _dio;

  Future<void> generateBarberCard(StyleSettings settings) async {
    state = state.copyWith(status: BarberCardStatus.generating, error: null);

    try {
      // Generate barber card using OpenAI
      final cardData = await _generateWithOpenAI(settings);

      state = state.copyWith(
        status: BarberCardStatus.completed,
        data: cardData,
      );

      dev.log('Barber card generated successfully');
    } catch (e) {
      dev.log('Barber card generation failed: $e');
      state = state.copyWith(
        status: BarberCardStatus.error,
        error: e.toString(),
      );
    }
  }

  Future<BarberCardData> _generateWithOpenAI(StyleSettings settings) async {
    final prompt = _buildPrompt(settings);

    final response = await _dio.post<Map<String, dynamic>>(
      'https://api.openai.com/v1/chat/completions',
      options: Options(
        headers: {
          'Authorization': 'Bearer ${EnvConfig.openAiApiKey}',
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'model': 'gpt-3.5-turbo',
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a professional barber assistant. Generate precise cutting instructions based on fade parameters. Respond with JSON containing: guardStart, guardEnd, heightLabel, summary, instructions.',
          },
          {
            'role': 'user',
            'content': prompt,
          },
        ],
        'temperature': 0.3,
        'max_tokens': 500,
      },
    );

    final data = response.data;
    if (data == null) throw Exception('No response data from OpenAI');
    final content = data['choices'][0]['message']['content'] as String;

    // Try to parse JSON from the response
    try {
      final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(content);
      if (jsonMatch != null) {
        final jsonData = json.decode(jsonMatch.group(0)!);
        return BarberCardData(
          guardStart: (jsonData['guardStart'] as String?) ??
              '#${_calculateGuardStart(settings)}',
          guardEnd: (jsonData['guardEnd'] as String?) ??
              '#${_calculateGuardEnd(settings)}',
          heightLabel: (jsonData['heightLabel'] as String?) ??
              '${settings.height.round()}% height',
          summary: (jsonData['summary'] as String?) ??
              _generateFallbackSummary(settings),
          instructions: (jsonData['instructions'] as String?) ??
              _generateFallbackInstructions(settings),
        );
      }
    } catch (e) {
      dev.log('Failed to parse OpenAI response as JSON: $e');
    }

    // Fallback to rule-based generation
    return _generateFallbackCard(settings);
  }

  String _buildPrompt(StyleSettings settings) {
    return '''
Generate barber cutting instructions for:
- Fade type: ${settings.fadeStyle.displayName}
- Height: ${settings.height.round()}% 
- Contrast: ${settings.contrast.round()}%
- Smoothness: ${settings.smoothness}
- Line-up: ${settings.lineup ? 'Yes' : 'No'}
- Side emphasis: ${settings.emphasiseSide ? 'Yes' : 'No'}

Provide JSON with:
- guardStart: Starting clipper guard (e.g. "#0")
- guardEnd: Ending clipper guard (e.g. "#3")  
- heightLabel: Height description (e.g. "65% height")
- summary: Brief style description (1 line)
- instructions: Step-by-step cutting guide (3-4 bullet points)
''';
  }

  BarberCardData _generateFallbackCard(StyleSettings settings) {
    return BarberCardData(
      guardStart: '#${_calculateGuardStart(settings)}',
      guardEnd: '#${_calculateGuardEnd(settings)}',
      heightLabel: '${settings.height.round()}% height',
      summary: _generateFallbackSummary(settings),
      instructions: _generateFallbackInstructions(settings),
    );
  }

  int _calculateGuardStart(StyleSettings settings) {
    switch (settings.fadeStyle) {
      case FadeStyle.skin:
        return 0;
      case FadeStyle.low:
      case FadeStyle.drop:
        return settings.contrast > 70 ? 0 : 1;
      case FadeStyle.mid:
      case FadeStyle.burst:
        return settings.contrast > 60 ? 0 : 1;
      case FadeStyle.high:
      case FadeStyle.temple:
        return 1;
      case FadeStyle.taper:
        return 2;
    }
  }

  int _calculateGuardEnd(StyleSettings settings) {
    final baseGuard = _calculateGuardStart(settings);
    final heightFactor = (settings.height / 25).round();
    return (baseGuard + 2 + heightFactor).clamp(2, 5);
  }

  String _generateFallbackSummary(StyleSettings settings) {
    final fade = settings.fadeStyle.displayName;
    final lineup = settings.lineup ? ' with sharp line-up' : '';
    return '$fade fade at ${settings.height.round()}% height$lineup';
  }

  String _generateFallbackInstructions(StyleSettings settings) {
    final start = _calculateGuardStart(settings);
    final end = _calculateGuardEnd(settings);
    final fade = settings.fadeStyle.displayName.toLowerCase();

    return '''• Start with #$start guard at the baseline
• Blend up to #$end guard at ${settings.height.round()}% height
• Use $fade fade technique with ${settings.smoothness > 0.7 ? 'smooth' : 'sharp'} transitions
• ${settings.lineup ? 'Finish with sharp line-up around hairline' : 'Keep natural hairline shape'}''';
  }

  void reset() {
    state = const BarberCardState();
  }
}

final barberCardControllerProvider =
    StateNotifierProvider<BarberCardController, BarberCardState>((ref) {
  final dio = ref.watch(dioProvider);
  return BarberCardController(dio);
});
