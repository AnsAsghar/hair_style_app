import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'style_models.freezed.dart';
part 'style_models.g.dart';

enum FadeStyle {
  low,
  mid,
  high,
  drop,
  burst,
  skin,
  taper,
  temple,
}

extension FadeStyleExt on FadeStyle {
  String get displayName {
    switch (this) {
      case FadeStyle.low:
        return 'Low';
      case FadeStyle.mid:
        return 'Mid';
      case FadeStyle.high:
        return 'High';
      case FadeStyle.drop:
        return 'Drop';
      case FadeStyle.burst:
        return 'Burst';
      case FadeStyle.skin:
        return 'Skin';
      case FadeStyle.taper:
        return 'Taper';
      case FadeStyle.temple:
        return 'Temple';
    }
  }
}

@freezed
class StyleSettings with _$StyleSettings {
  const factory StyleSettings({
    @Default(FadeStyle.mid) FadeStyle fadeStyle,
    @Default(60.0) double height,
    @Default(40.0) double contrast,
    @Default(0.7) double smoothness,
    @Default(false) bool lineup,
    @Default(false) bool emphasiseSide,
  }) = _StyleSettings;

  factory StyleSettings.fromJson(Map<String, dynamic> json) =>
      _$StyleSettingsFromJson(json);
}

@freezed
class PreviewState with _$PreviewState {
  const factory PreviewState({
    String? imagePath,
    String? maskPath,
    @JsonKey(includeFromJson: false, includeToJson: false) Uint8List? imageBytes,
    @Default(StyleSettings()) StyleSettings styleSettings,
    @Default(false) bool isProcessing,
    String? error,
    DateTime? lastUpdateTime,
  }) = _PreviewState;

  factory PreviewState.fromJson(Map<String, dynamic> json) =>
      _$PreviewStateFromJson(json);
}
