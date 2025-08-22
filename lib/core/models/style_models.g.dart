// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'style_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StyleSettingsImpl _$$StyleSettingsImplFromJson(Map<String, dynamic> json) =>
    _$StyleSettingsImpl(
      fadeStyle: $enumDecodeNullable(_$FadeStyleEnumMap, json['fadeStyle']) ??
          FadeStyle.mid,
      height: (json['height'] as num?)?.toDouble() ?? 60.0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 40.0,
      smoothness: (json['smoothness'] as num?)?.toDouble() ?? 0.7,
      lineup: json['lineup'] as bool? ?? false,
      emphasiseSide: json['emphasiseSide'] as bool? ?? false,
    );

Map<String, dynamic> _$$StyleSettingsImplToJson(_$StyleSettingsImpl instance) =>
    <String, dynamic>{
      'fadeStyle': _$FadeStyleEnumMap[instance.fadeStyle]!,
      'height': instance.height,
      'contrast': instance.contrast,
      'smoothness': instance.smoothness,
      'lineup': instance.lineup,
      'emphasiseSide': instance.emphasiseSide,
    };

const _$FadeStyleEnumMap = {
  FadeStyle.low: 'low',
  FadeStyle.mid: 'mid',
  FadeStyle.high: 'high',
  FadeStyle.drop: 'drop',
  FadeStyle.burst: 'burst',
  FadeStyle.skin: 'skin',
  FadeStyle.taper: 'taper',
  FadeStyle.temple: 'temple',
};

_$PreviewStateImpl _$$PreviewStateImplFromJson(Map<String, dynamic> json) =>
    _$PreviewStateImpl(
      imagePath: json['imagePath'] as String?,
      maskPath: json['maskPath'] as String?,
      styleSettings: json['styleSettings'] == null
          ? const StyleSettings()
          : StyleSettings.fromJson(
              json['styleSettings'] as Map<String, dynamic>),
      isProcessing: json['isProcessing'] as bool? ?? false,
      error: json['error'] as String?,
      lastUpdateTime: json['lastUpdateTime'] == null
          ? null
          : DateTime.parse(json['lastUpdateTime'] as String),
    );

Map<String, dynamic> _$$PreviewStateImplToJson(_$PreviewStateImpl instance) =>
    <String, dynamic>{
      'imagePath': instance.imagePath,
      'maskPath': instance.maskPath,
      'styleSettings': instance.styleSettings,
      'isProcessing': instance.isProcessing,
      'error': instance.error,
      'lastUpdateTime': instance.lastUpdateTime?.toIso8601String(),
    };
