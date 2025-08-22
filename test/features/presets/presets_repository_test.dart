import 'package:flutter_test/flutter_test.dart';
import 'package:hairstyle_app/core/models/preset_models.dart';
import 'package:hairstyle_app/core/models/style_models.dart';
import 'package:hairstyle_app/features/presets/presets_repository.dart';

void main() {
  group('PresetsRepository', () {
    late PresetsRepository repository;

    setUp(() {
      repository = PresetsRepository();
    });

    test('getAllPresets returns all presets', () {
      final presets = repository.getAllPresets();
      expect(presets.isNotEmpty, true);
      expect(presets.length, greaterThanOrEqualTo(6));
    });

    test('getPopularPresets returns only popular presets', () {
      final popularPresets = repository.getPopularPresets();
      expect(popularPresets.isNotEmpty, true);

      for (final preset in popularPresets) {
        expect(preset.isPopular, true);
      }
    });

    test('getPresetsByTexture filters correctly', () {
      final straightPresets =
          repository.getPresetsByTexture(HairTexture.straight);
      expect(straightPresets.isNotEmpty, true);

      for (final preset in straightPresets) {
        expect(preset.hairTexture, HairTexture.straight);
      }
    });

    test('getFilteredPresets with no filters returns all', () {
      final filter = const PresetFilter();
      final filteredPresets = repository.getFilteredPresets(filter);
      final allPresets = repository.getAllPresets();

      expect(filteredPresets.length, allPresets.length);
    });

    test('getFilteredPresets with hair texture filter', () {
      final filter = const PresetFilter(hairTexture: HairTexture.wavy);
      final filteredPresets = repository.getFilteredPresets(filter);

      for (final preset in filteredPresets) {
        expect(preset.hairTexture, HairTexture.wavy);
      }
    });

    test('getFilteredPresets with popular filter', () {
      final filter = const PresetFilter(popularOnly: true);
      final filteredPresets = repository.getFilteredPresets(filter);

      for (final preset in filteredPresets) {
        expect(preset.isPopular, true);
      }
    });

    test('getPresetById returns correct preset', () {
      final allPresets = repository.getAllPresets();
      final firstPreset = allPresets.first;

      final foundPreset = repository.getPresetById(firstPreset.id);
      expect(foundPreset, isNotNull);
      expect(foundPreset!.id, firstPreset.id);
      expect(foundPreset.name, firstPreset.name);
    });

    test('getPresetById returns null for invalid id', () {
      final foundPreset = repository.getPresetById('invalid_id');
      expect(foundPreset, isNull);
    });

    test('presets have required fields', () {
      final presets = repository.getAllPresets();

      for (final preset in presets) {
        expect(preset.id.isNotEmpty, true);
        expect(preset.name.isNotEmpty, true);
        expect(preset.description.isNotEmpty, true);
        expect(preset.imagePath.isNotEmpty, true);
        expect(preset.styleSettings, isNotNull);
      }
    });

    test('presets have diverse fade styles', () {
      final presets = repository.getAllPresets();
      final fadeStyles = presets.map((p) => p.styleSettings.fadeStyle).toSet();

      // Should have multiple different fade styles
      expect(fadeStyles.length, greaterThan(1));
    });
  });
}
