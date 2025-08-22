// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preset_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StylePreset _$StylePresetFromJson(Map<String, dynamic> json) {
  return _StylePreset.fromJson(json);
}

/// @nodoc
mixin _$StylePreset {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  StyleSettings get styleSettings => throw _privateConstructorUsedError;
  HairTexture get hairTexture => throw _privateConstructorUsedError;
  String get imagePath => throw _privateConstructorUsedError;
  bool get isPopular => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;

  /// Serializes this StylePreset to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StylePreset
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StylePresetCopyWith<StylePreset> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StylePresetCopyWith<$Res> {
  factory $StylePresetCopyWith(
          StylePreset value, $Res Function(StylePreset) then) =
      _$StylePresetCopyWithImpl<$Res, StylePreset>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      StyleSettings styleSettings,
      HairTexture hairTexture,
      String imagePath,
      bool isPopular,
      List<String> tags});

  $StyleSettingsCopyWith<$Res> get styleSettings;
}

/// @nodoc
class _$StylePresetCopyWithImpl<$Res, $Val extends StylePreset>
    implements $StylePresetCopyWith<$Res> {
  _$StylePresetCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StylePreset
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? styleSettings = null,
    Object? hairTexture = null,
    Object? imagePath = null,
    Object? isPopular = null,
    Object? tags = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      styleSettings: null == styleSettings
          ? _value.styleSettings
          : styleSettings // ignore: cast_nullable_to_non_nullable
              as StyleSettings,
      hairTexture: null == hairTexture
          ? _value.hairTexture
          : hairTexture // ignore: cast_nullable_to_non_nullable
              as HairTexture,
      imagePath: null == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String,
      isPopular: null == isPopular
          ? _value.isPopular
          : isPopular // ignore: cast_nullable_to_non_nullable
              as bool,
      tags: null == tags
          ? _value.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }

  /// Create a copy of StylePreset
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StyleSettingsCopyWith<$Res> get styleSettings {
    return $StyleSettingsCopyWith<$Res>(_value.styleSettings, (value) {
      return _then(_value.copyWith(styleSettings: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$StylePresetImplCopyWith<$Res>
    implements $StylePresetCopyWith<$Res> {
  factory _$$StylePresetImplCopyWith(
          _$StylePresetImpl value, $Res Function(_$StylePresetImpl) then) =
      __$$StylePresetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      StyleSettings styleSettings,
      HairTexture hairTexture,
      String imagePath,
      bool isPopular,
      List<String> tags});

  @override
  $StyleSettingsCopyWith<$Res> get styleSettings;
}

/// @nodoc
class __$$StylePresetImplCopyWithImpl<$Res>
    extends _$StylePresetCopyWithImpl<$Res, _$StylePresetImpl>
    implements _$$StylePresetImplCopyWith<$Res> {
  __$$StylePresetImplCopyWithImpl(
      _$StylePresetImpl _value, $Res Function(_$StylePresetImpl) _then)
      : super(_value, _then);

  /// Create a copy of StylePreset
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? styleSettings = null,
    Object? hairTexture = null,
    Object? imagePath = null,
    Object? isPopular = null,
    Object? tags = null,
  }) {
    return _then(_$StylePresetImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      styleSettings: null == styleSettings
          ? _value.styleSettings
          : styleSettings // ignore: cast_nullable_to_non_nullable
              as StyleSettings,
      hairTexture: null == hairTexture
          ? _value.hairTexture
          : hairTexture // ignore: cast_nullable_to_non_nullable
              as HairTexture,
      imagePath: null == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String,
      isPopular: null == isPopular
          ? _value.isPopular
          : isPopular // ignore: cast_nullable_to_non_nullable
              as bool,
      tags: null == tags
          ? _value._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$StylePresetImpl implements _StylePreset {
  const _$StylePresetImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.styleSettings,
      required this.hairTexture,
      required this.imagePath,
      this.isPopular = false,
      final List<String> tags = const []})
      : _tags = tags;

  factory _$StylePresetImpl.fromJson(Map<String, dynamic> json) =>
      _$$StylePresetImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final StyleSettings styleSettings;
  @override
  final HairTexture hairTexture;
  @override
  final String imagePath;
  @override
  @JsonKey()
  final bool isPopular;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  String toString() {
    return 'StylePreset(id: $id, name: $name, description: $description, styleSettings: $styleSettings, hairTexture: $hairTexture, imagePath: $imagePath, isPopular: $isPopular, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StylePresetImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.styleSettings, styleSettings) ||
                other.styleSettings == styleSettings) &&
            (identical(other.hairTexture, hairTexture) ||
                other.hairTexture == hairTexture) &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.isPopular, isPopular) ||
                other.isPopular == isPopular) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      styleSettings,
      hairTexture,
      imagePath,
      isPopular,
      const DeepCollectionEquality().hash(_tags));

  /// Create a copy of StylePreset
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StylePresetImplCopyWith<_$StylePresetImpl> get copyWith =>
      __$$StylePresetImplCopyWithImpl<_$StylePresetImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StylePresetImplToJson(
      this,
    );
  }
}

abstract class _StylePreset implements StylePreset {
  const factory _StylePreset(
      {required final String id,
      required final String name,
      required final String description,
      required final StyleSettings styleSettings,
      required final HairTexture hairTexture,
      required final String imagePath,
      final bool isPopular,
      final List<String> tags}) = _$StylePresetImpl;

  factory _StylePreset.fromJson(Map<String, dynamic> json) =
      _$StylePresetImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  StyleSettings get styleSettings;
  @override
  HairTexture get hairTexture;
  @override
  String get imagePath;
  @override
  bool get isPopular;
  @override
  List<String> get tags;

  /// Create a copy of StylePreset
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StylePresetImplCopyWith<_$StylePresetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PresetFilter _$PresetFilterFromJson(Map<String, dynamic> json) {
  return _PresetFilter.fromJson(json);
}

/// @nodoc
mixin _$PresetFilter {
  HairTexture? get hairTexture => throw _privateConstructorUsedError;
  bool get popularOnly => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;

  /// Serializes this PresetFilter to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PresetFilter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PresetFilterCopyWith<PresetFilter> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PresetFilterCopyWith<$Res> {
  factory $PresetFilterCopyWith(
          PresetFilter value, $Res Function(PresetFilter) then) =
      _$PresetFilterCopyWithImpl<$Res, PresetFilter>;
  @useResult
  $Res call({HairTexture? hairTexture, bool popularOnly, List<String> tags});
}

/// @nodoc
class _$PresetFilterCopyWithImpl<$Res, $Val extends PresetFilter>
    implements $PresetFilterCopyWith<$Res> {
  _$PresetFilterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PresetFilter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? hairTexture = freezed,
    Object? popularOnly = null,
    Object? tags = null,
  }) {
    return _then(_value.copyWith(
      hairTexture: freezed == hairTexture
          ? _value.hairTexture
          : hairTexture // ignore: cast_nullable_to_non_nullable
              as HairTexture?,
      popularOnly: null == popularOnly
          ? _value.popularOnly
          : popularOnly // ignore: cast_nullable_to_non_nullable
              as bool,
      tags: null == tags
          ? _value.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PresetFilterImplCopyWith<$Res>
    implements $PresetFilterCopyWith<$Res> {
  factory _$$PresetFilterImplCopyWith(
          _$PresetFilterImpl value, $Res Function(_$PresetFilterImpl) then) =
      __$$PresetFilterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({HairTexture? hairTexture, bool popularOnly, List<String> tags});
}

/// @nodoc
class __$$PresetFilterImplCopyWithImpl<$Res>
    extends _$PresetFilterCopyWithImpl<$Res, _$PresetFilterImpl>
    implements _$$PresetFilterImplCopyWith<$Res> {
  __$$PresetFilterImplCopyWithImpl(
      _$PresetFilterImpl _value, $Res Function(_$PresetFilterImpl) _then)
      : super(_value, _then);

  /// Create a copy of PresetFilter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? hairTexture = freezed,
    Object? popularOnly = null,
    Object? tags = null,
  }) {
    return _then(_$PresetFilterImpl(
      hairTexture: freezed == hairTexture
          ? _value.hairTexture
          : hairTexture // ignore: cast_nullable_to_non_nullable
              as HairTexture?,
      popularOnly: null == popularOnly
          ? _value.popularOnly
          : popularOnly // ignore: cast_nullable_to_non_nullable
              as bool,
      tags: null == tags
          ? _value._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PresetFilterImpl implements _PresetFilter {
  const _$PresetFilterImpl(
      {this.hairTexture,
      this.popularOnly = false,
      final List<String> tags = const []})
      : _tags = tags;

  factory _$PresetFilterImpl.fromJson(Map<String, dynamic> json) =>
      _$$PresetFilterImplFromJson(json);

  @override
  final HairTexture? hairTexture;
  @override
  @JsonKey()
  final bool popularOnly;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  String toString() {
    return 'PresetFilter(hairTexture: $hairTexture, popularOnly: $popularOnly, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PresetFilterImpl &&
            (identical(other.hairTexture, hairTexture) ||
                other.hairTexture == hairTexture) &&
            (identical(other.popularOnly, popularOnly) ||
                other.popularOnly == popularOnly) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, hairTexture, popularOnly,
      const DeepCollectionEquality().hash(_tags));

  /// Create a copy of PresetFilter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PresetFilterImplCopyWith<_$PresetFilterImpl> get copyWith =>
      __$$PresetFilterImplCopyWithImpl<_$PresetFilterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PresetFilterImplToJson(
      this,
    );
  }
}

abstract class _PresetFilter implements PresetFilter {
  const factory _PresetFilter(
      {final HairTexture? hairTexture,
      final bool popularOnly,
      final List<String> tags}) = _$PresetFilterImpl;

  factory _PresetFilter.fromJson(Map<String, dynamic> json) =
      _$PresetFilterImpl.fromJson;

  @override
  HairTexture? get hairTexture;
  @override
  bool get popularOnly;
  @override
  List<String> get tags;

  /// Create a copy of PresetFilter
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PresetFilterImplCopyWith<_$PresetFilterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
