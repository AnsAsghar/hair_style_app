import 'package:flutter_test/flutter_test.dart';
import 'package:hairstyle_app/core/models/style_models.dart';
import 'package:hairstyle_app/features/preview/preview_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  group('PreviewController', () {
    late ProviderContainer container;
    late PreviewController controller;

    setUp(() {
      container = ProviderContainer();
      controller = container.read(previewControllerProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state is correct', () {
      final state = container.read(previewControllerProvider);
      expect(state.imagePath, isNull);
      expect(state.styleSettings.fadeStyle, FadeStyle.mid);
      expect(state.styleSettings.height, 60.0);
      expect(state.isProcessing, false);
    });

    test('updateFadeStyle updates the style', () {
      controller.updateFadeStyle(FadeStyle.high);

      final state = container.read(previewControllerProvider);
      expect(state.styleSettings.fadeStyle, FadeStyle.high);
      expect(state.lastUpdateTime, isNotNull);
    });

    test('updateHeight updates the height value', () {
      controller.updateHeight(80.0);

      final state = container.read(previewControllerProvider);
      expect(state.styleSettings.height, 80.0);
    });

    test('resetSettings resets to defaults', () {
      // Change some values first
      controller.updateFadeStyle(FadeStyle.high);
      controller.updateHeight(80.0);
      controller.updateLineup(true);

      // Reset
      controller.resetSettings();

      final state = container.read(previewControllerProvider);
      expect(state.styleSettings.fadeStyle, FadeStyle.mid);
      expect(state.styleSettings.height, 60.0);
      expect(state.styleSettings.lineup, false);
    });

    test('performance tracking works', () {
      // Simulate rapid updates to test throttling
      for (int i = 0; i < 5; i++) {
        controller.updateHeight(i * 10.0);
      }

      final state = container.read(previewControllerProvider);
      expect(state.lastUpdateTime, isNotNull);
    });
  });
}
