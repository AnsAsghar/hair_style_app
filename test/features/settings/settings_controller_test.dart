import 'package:flutter_test/flutter_test.dart';
import 'package:hairstyle_app/features/settings/settings_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsController', () {
    late ProviderContainer container;
    late SettingsController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      controller = container.read(settingsControllerProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state is correct', () {
      final state = container.read(settingsControllerProvider);
      expect(state.hasHQConsent, false);
      expect(state.hapticsEnabled, true);
      expect(state.useMetricUnits, false);
      expect(state.defaultWatermark, false);
    });

    test('setHapticsEnabled updates state', () async {
      await controller.setHapticsEnabled(false);

      final state = container.read(settingsControllerProvider);
      expect(state.hapticsEnabled, false);
    });

    test('setUseMetricUnits updates state', () async {
      await controller.setUseMetricUnits(true);

      final state = container.read(settingsControllerProvider);
      expect(state.useMetricUnits, true);
    });

    test('setDefaultWatermark updates state', () async {
      await controller.setDefaultWatermark(true);

      final state = container.read(settingsControllerProvider);
      expect(state.defaultWatermark, true);
    });

    test('deleteAllData resets to defaults', () async {
      // Change some values first
      await controller.setHapticsEnabled(false);
      await controller.setUseMetricUnits(true);
      await controller.setDefaultWatermark(true);

      // Delete all data
      await controller.deleteAllData();

      final state = container.read(settingsControllerProvider);
      expect(state.hapticsEnabled, true);
      expect(state.useMetricUnits, false);
      expect(state.defaultWatermark, false);
    });
  });
}
