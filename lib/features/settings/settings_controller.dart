import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../render_hq/consent_modal.dart';

class SettingsState {
  const SettingsState({
    this.hasHQConsent = false,
    this.hapticsEnabled = true,
    this.useMetricUnits = false,
    this.defaultWatermark = false,
  });

  final bool hasHQConsent;
  final bool hapticsEnabled;
  final bool useMetricUnits;
  final bool defaultWatermark;

  SettingsState copyWith({
    bool? hasHQConsent,
    bool? hapticsEnabled,
    bool? useMetricUnits,
    bool? defaultWatermark,
  }) {
    return SettingsState(
      hasHQConsent: hasHQConsent ?? this.hasHQConsent,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      useMetricUnits: useMetricUnits ?? this.useMetricUnits,
      defaultWatermark: defaultWatermark ?? this.defaultWatermark,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController() : super(const SettingsState()) {
    loadSettings();
  }

  static const String _hapticsKey = 'haptics_enabled';
  static const String _metricUnitsKey = 'use_metric_units';
  static const String _defaultWatermarkKey = 'default_watermark';

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final hasConsent = await ConsentModal.hasUserConsented();

    state = state.copyWith(
      hasHQConsent: hasConsent,
      hapticsEnabled: prefs.getBool(_hapticsKey) ?? true,
      useMetricUnits: prefs.getBool(_metricUnitsKey) ?? false,
      defaultWatermark: prefs.getBool(_defaultWatermarkKey) ?? false,
    );
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, enabled);
    state = state.copyWith(hapticsEnabled: enabled);
  }

  Future<void> setUseMetricUnits(bool useMetric) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_metricUnitsKey, useMetric);
    state = state.copyWith(useMetricUnits: useMetric);
  }

  Future<void> setDefaultWatermark(bool defaultWatermark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_defaultWatermarkKey, defaultWatermark);
    state = state.copyWith(defaultWatermark: defaultWatermark);
  }

  Future<void> deleteAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // Reset consent
    await ConsentModal.resetConsent();

    // Reset state to defaults
    state = const SettingsState();
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController();
});
