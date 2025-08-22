// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preset_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StylePresetImpl _$$StylePresetImplFromJson(Map<String, dynamic> json) =>
    _$StylePresetImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      styleSettings:
          StyleSettings.fromJson(json['styleSettings'] as Map<String, dynamic>),
      hairTexture: $enumDecode(_$HairTextureEnumMap, json['hairTexture']),
      imagePath: json['imagePath'] as String,
      isPopular: json['isPopular'] as bool? ?? false,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
    );

Map<String, dynamic> _$$StylePresetImplToJson(_$StylePresetImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'styleSettings': instance.styleSettings,
      'hairTexture': _$HairTextureEnumMap[instance.hairTexture]!,
      'imagePath': instance.imagePath,
      'isPopular': instance.isPopular,
      'tags': instance.tags,
    };

const _$HairTextureEnumMap = {
  HairTexture.straight: 'straight',
  HairTexture.wavy: 'wavy',
  HairTexture.curly: 'curly',
};

_$PresetFilterImpl _$$PresetFilterImplFromJson(Map<String, dynamic> json) =>
    _$PresetFilterImpl(
      hairTexture:
          $enumDecodeNullable(_$HairTextureEnumMap, json['hairTexture']),
      popularOnly: json['popularOnly'] as bool? ?? false,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
    );

Map<String, dynamic> _$$PresetFilterImplToJson(_$PresetFilterImpl instance) =>
    <String, dynamic>{
      'hairTexture': _$HairTextureEnumMap[instance.hairTexture],
      'popularOnly': instance.popularOnly,
      'tags': instance.tags,
    };
