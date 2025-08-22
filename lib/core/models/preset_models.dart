import 'package:freezed_annotation/freezed_annotation.dart';

import 'style_models.dart';

part 'preset_models.freezed.dart';
part 'preset_models.g.dart';

enum HairTexture {
  straight,
  wavy,
  curly,
}

extension HairTextureExt on HairTexture {
  String get displayName {
    switch (this) {
      case HairTexture.straight:
        return 'Straight';
      case HairTexture.wavy:
        return 'Wavy';
      case HairTexture.curly:
        return 'Curly';
    }
  }
}

@freezed
class StylePreset with _$StylePreset {
  const factory StylePreset({
    required String id,
    required String name,
    required String description,
    required StyleSettings styleSettings,
    required HairTexture hairTexture,
    required String imagePath,
    @Default(false) bool isPopular,
    @Default([]) List<String> tags,
  }) = _StylePreset;

  factory StylePreset.fromJson(Map<String, dynamic> json) =>
      _$StylePresetFromJson(json);
}

@freezed
class PresetFilter with _$PresetFilter {
  const factory PresetFilter({
    HairTexture? hairTexture,
    @Default(false) bool popularOnly,
    @Default([]) List<String> tags,
  }) = _PresetFilter;

  factory PresetFilter.fromJson(Map<String, dynamic> json) =>
      _$PresetFilterFromJson(json);
}
