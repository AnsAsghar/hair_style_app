import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/models/preset_models.dart';
import '../../core/models/style_models.dart';

class PresetsRepository {
  // Mock data for now - in production this would come from assets or API
  static final List<StylePreset> _presets = [
    StylePreset(
      id: 'low_fade_straight',
      name: 'Low Fade + Clean Cut',
      description: 'Classic low fade with clean top styling',
      styleSettings: const StyleSettings(
        fadeStyle: FadeStyle.low,
        height: 30.0,
        contrast: 60.0,
        smoothness: 0.8,
        lineup: true,
      ),
      hairTexture: HairTexture.straight,
      imagePath: 'assets/images/presets/low_fade_straight.jpg',
      isPopular: true,
      tags: ['professional', 'classic'],
    ),
    StylePreset(
      id: 'mid_fade_textured',
      name: 'Mid Fade + Textured Crop',
      description: 'Modern mid fade with textured top',
      styleSettings: const StyleSettings(
        fadeStyle: FadeStyle.mid,
        height: 60.0,
        contrast: 40.0,
        smoothness: 0.6,
        lineup: true,
      ),
      hairTexture: HairTexture.straight,
      imagePath: 'assets/images/presets/mid_fade_textured.jpg',
      isPopular: true,
      tags: ['modern', 'trendy'],
    ),
    StylePreset(
      id: 'high_fade_quiff',
      name: 'High Fade + Quiff',
      description: 'Bold high fade with styled quiff',
      styleSettings: const StyleSettings(
        fadeStyle: FadeStyle.high,
        height: 85.0,
        contrast: 70.0,
        smoothness: 0.5,
        lineup: true,
      ),
      hairTexture: HairTexture.wavy,
      imagePath: 'assets/images/presets/high_fade_quiff.jpg',
      isPopular: false,
      tags: ['bold', 'styled'],
    ),
    StylePreset(
      id: 'drop_fade_waves',
      name: 'Drop Fade + Waves',
      description: 'Stylish drop fade highlighting natural waves',
      styleSettings: const StyleSettings(
        fadeStyle: FadeStyle.drop,
        height: 45.0,
        contrast: 50.0,
        smoothness: 0.9,
        lineup: false,
      ),
      hairTexture: HairTexture.wavy,
      imagePath: 'assets/images/presets/drop_fade_waves.jpg',
      isPopular: true,
      tags: ['natural', 'wavy'],
    ),
    StylePreset(
      id: 'burst_fade_curly',
      name: 'Burst Fade + Curls',
      description: 'Burst fade designed for curly hair',
      styleSettings: const StyleSettings(
        fadeStyle: FadeStyle.burst,
        height: 55.0,
        contrast: 45.0,
        smoothness: 0.7,
        lineup: false,
      ),
      hairTexture: HairTexture.curly,
      imagePath: 'assets/images/presets/burst_fade_curly.jpg',
      isPopular: false,
      tags: ['curly', 'unique'],
    ),
    StylePreset(
      id: 'skin_fade_slick',
      name: 'Skin Fade + Slick Back',
      description: 'Ultra-clean skin fade with slicked styling',
      styleSettings: const StyleSettings(
        fadeStyle: FadeStyle.skin,
        height: 70.0,
        contrast: 80.0,
        smoothness: 0.4,
        lineup: true,
      ),
      hairTexture: HairTexture.straight,
      imagePath: 'assets/images/presets/skin_fade_slick.jpg',
      isPopular: true,
      tags: ['clean', 'sharp'],
    ),
  ];

  List<StylePreset> getAllPresets() {
    return List.unmodifiable(_presets);
  }

  List<StylePreset> getFilteredPresets(PresetFilter filter) {
    return _presets.where((preset) {
      if (filter.hairTexture != null &&
          preset.hairTexture != filter.hairTexture) {
        return false;
      }
      if (filter.popularOnly && !preset.isPopular) {
        return false;
      }
      if (filter.tags.isNotEmpty) {
        final hasMatchingTag =
            filter.tags.any((tag) => preset.tags.contains(tag));
        if (!hasMatchingTag) return false;
      }
      return true;
    }).toList();
  }

  StylePreset? getPresetById(String id) {
    try {
      return _presets.firstWhere((preset) => preset.id == id);
    } catch (e) {
      return null;
    }
  }

  List<StylePreset> getPopularPresets() {
    return _presets.where((preset) => preset.isPopular).toList();
  }

  List<StylePreset> getPresetsByTexture(HairTexture texture) {
    return _presets.where((preset) => preset.hairTexture == texture).toList();
  }
}

final presetsRepositoryProvider = Provider<PresetsRepository>((ref) {
  return PresetsRepository();
});
