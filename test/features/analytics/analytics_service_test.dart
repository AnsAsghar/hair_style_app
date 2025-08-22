import 'package:flutter_test/flutter_test.dart';
import 'package:hairstyle_app/core/analytics/analytics_service.dart';
import 'package:hairstyle_app/core/models/style_models.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  group('AnalyticsController', () {
    late ProviderContainer container;
    late AnalyticsController controller;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          analyticsServiceProvider.overrideWithValue(DebugAnalyticsService()),
        ],
      );
      controller = container.read(analyticsControllerProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state is empty', () {
      final events = container.read(analyticsControllerProvider);
      expect(events, isEmpty);
    });

    test('trackEvent adds event to state', () async {
      await controller.trackEvent(AnalyticsEvent.appStart);

      final events = container.read(analyticsControllerProvider);
      expect(events.length, 1);
      expect(events.first.event, AnalyticsEvent.appStart);
    });

    test('trackStyleSelect tracks correctly', () async {
      await controller.trackStyleSelect(FadeStyle.high);

      final events = container.read(analyticsControllerProvider);
      expect(events.length, 1);
      expect(events.first.event, AnalyticsEvent.styleSelect);
      expect(events.first.properties['style'], 'high');
      expect(events.first.properties['display_name'], 'High');
    });

    test('trackSliderChange tracks correctly', () async {
      await controller.trackSliderChange('height', 75.0);

      final events = container.read(analyticsControllerProvider);
      expect(events.length, 1);
      expect(events.first.event, AnalyticsEvent.sliderChange);
      expect(events.first.properties['slider_type'], 'height');
      expect(events.first.properties['value'], 75);
    });

    test('clearEvents empties state', () async {
      await controller.trackEvent(AnalyticsEvent.appStart);
      await controller.trackEvent(AnalyticsEvent.previewInit);

      expect(container.read(analyticsControllerProvider).length, 2);

      controller.clearEvents();

      expect(container.read(analyticsControllerProvider), isEmpty);
    });

    test('limits to 100 events', () async {
      // Add 150 events
      for (int i = 0; i < 150; i++) {
        await controller.trackEvent(AnalyticsEvent.sliderChange, {'index': i});
      }

      final events = container.read(analyticsControllerProvider);
      expect(events.length, 100);

      // Should keep the latest 100
      expect(events.first.properties['index'], 50);
      expect(events.last.properties['index'], 149);
    });
  });
}
