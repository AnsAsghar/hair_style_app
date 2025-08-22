import 'dart:developer' as dev;

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../config/env_config.dart';
import '../models/style_models.dart';

enum AnalyticsEvent {
  appStart,
  previewInit,
  sliderChange,
  styleSelect,
  presetApply,
  hqRequest,
  hqComplete,
  share,
  save,
  barberCardGenerate,
  settingsOpen,
  consentGiven,
  errorOccurred,
}

class AnalyticsEventData {
  const AnalyticsEventData({
    required this.event,
    this.properties = const {},
    this.timestamp,
  });

  final AnalyticsEvent event;
  final Map<String, dynamic> properties;
  final DateTime? timestamp;

  AnalyticsEventData copyWith({
    AnalyticsEvent? event,
    Map<String, dynamic>? properties,
    DateTime? timestamp,
  }) {
    return AnalyticsEventData(
      event: event ?? this.event,
      properties: properties ?? this.properties,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

abstract class AnalyticsService {
  Future<void> track(AnalyticsEvent event, [Map<String, dynamic>? properties]);
  Future<void> setUserProperty(String key, dynamic value);
  Future<void> setUserConsent(bool hasConsent);
}

class DebugAnalyticsService implements AnalyticsService {
  @override
  Future<void> track(AnalyticsEvent event,
      [Map<String, dynamic>? properties]) async {
    if (EnvConfig.debugMode) {
      dev.log('📊 Analytics: ${event.name} ${properties ?? ""}');
    }
  }

  @override
  Future<void> setUserProperty(String key, dynamic value) async {
    if (EnvConfig.debugMode) {
      dev.log('👤 User Property: $key = $value');
    }
  }

  @override
  Future<void> setUserConsent(bool hasConsent) async {
    if (EnvConfig.debugMode) {
      dev.log('🔒 Consent: $hasConsent');
    }
  }
}

// No-op service for production when analytics are disabled
class NoOpAnalyticsService implements AnalyticsService {
  @override
  Future<void> track(AnalyticsEvent event,
      [Map<String, dynamic>? properties]) async {}

  @override
  Future<void> setUserProperty(String key, dynamic value) async {}

  @override
  Future<void> setUserConsent(bool hasConsent) async {}
}

class AnalyticsController extends StateNotifier<List<AnalyticsEventData>> {
  AnalyticsController(this._service) : super([]);

  final AnalyticsService _service;

  Future<void> trackEvent(
    AnalyticsEvent event, [
    Map<String, dynamic>? properties,
  ]) async {
    final eventData = AnalyticsEventData(
      event: event,
      properties: properties ?? {},
      timestamp: DateTime.now(),
    );

    // Store locally for debug view
    state = [...state, eventData];

    // Keep only last 100 events
    if (state.length > 100) {
      state = state.sublist(state.length - 100);
    }

    await _service.track(event, properties);
  }

  Future<void> trackPreviewInit(String? imagePath) async {
    await trackEvent(AnalyticsEvent.previewInit, {
      'has_image': imagePath != null,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> trackSliderChange(String sliderType, double value) async {
    await trackEvent(AnalyticsEvent.sliderChange, {
      'slider_type': sliderType,
      'value': value.round(),
    });
  }

  Future<void> trackStyleSelect(FadeStyle style) async {
    await trackEvent(AnalyticsEvent.styleSelect, {
      'style': style.name,
      'display_name': style.displayName,
    });
  }

  Future<void> trackPresetApply(String presetId, String presetName) async {
    await trackEvent(AnalyticsEvent.presetApply, {
      'preset_id': presetId,
      'preset_name': presetName,
    });
  }

  Future<void> trackHQRequest(String quality, bool fromCache) async {
    await trackEvent(AnalyticsEvent.hqRequest, {
      'quality': quality,
      'from_cache': fromCache,
    });
  }

  Future<void> trackHQComplete(
      String quality, bool fromCache, int durationMs) async {
    await trackEvent(AnalyticsEvent.hqComplete, {
      'quality': quality,
      'from_cache': fromCache,
      'duration_ms': durationMs,
    });
  }

  Future<void> trackShare(String shareType) async {
    await trackEvent(AnalyticsEvent.share, {
      'share_type': shareType,
    });
  }

  Future<void> trackSave(bool withWatermark) async {
    await trackEvent(AnalyticsEvent.save, {
      'with_watermark': withWatermark,
    });
  }

  Future<void> trackBarberCardGenerate(FadeStyle style) async {
    await trackEvent(AnalyticsEvent.barberCardGenerate, {
      'style': style.name,
    });
  }

  Future<void> trackError(String error, String? context) async {
    await trackEvent(AnalyticsEvent.errorOccurred, {
      'error': error,
      'context': context ?? 'unknown',
    });
  }

  void clearEvents() {
    state = [];
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  // In a real app, you'd check user consent and app configuration here
  if (EnvConfig.debugMode) {
    return DebugAnalyticsService();
  }
  return NoOpAnalyticsService();
});

final analyticsControllerProvider =
    StateNotifierProvider<AnalyticsController, List<AnalyticsEventData>>((ref) {
  final service = ref.watch(analyticsServiceProvider);
  return AnalyticsController(service);
});
