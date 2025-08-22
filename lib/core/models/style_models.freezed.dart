// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'style_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StyleSettings _$StyleSettingsFromJson(Map<String, dynamic> json) {
  return _StyleSettings.fromJson(json);
}

/// @nodoc
mixin _$StyleSettings {
  FadeStyle get fadeStyle => throw _privateConstructorUsedError;
  double get height => throw _privateConstructorUsedError;
  double get contrast => throw _privateConstructorUsedError;
  double get smoothness => throw _privateConstructorUsedError;
  bool get lineup => throw _privateConstructorUsedError;
  bool get emphasiseSide => throw _privateConstructorUsedError;

  /// Serializes this StyleSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StyleSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StyleSettingsCopyWith<StyleSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StyleSettingsCopyWith<$Res> {
  factory $StyleSettingsCopyWith(
          StyleSettings value, $Res Function(StyleSettings) then) =
      _$StyleSettingsCopyWithImpl<$Res, StyleSettings>;
  @useResult
  $Res call(
      {FadeStyle fadeStyle,
      double height,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide});
}

/// @nodoc
class _$StyleSettingsCopyWithImpl<$Res, $Val extends StyleSettings>
    implements $StyleSettingsCopyWith<$Res> {
  _$StyleSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StyleSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fadeStyle = null,
    Object? height = null,
    Object? contrast = null,
    Object? smoothness = null,
    Object? lineup = null,
    Object? emphasiseSide = null,
  }) {
    return _then(_value.copyWith(
      fadeStyle: null == fadeStyle
          ? _value.fadeStyle
          : fadeStyle // ignore: cast_nullable_to_non_nullable
              as FadeStyle,
      height: null == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double,
      contrast: null == contrast
          ? _value.contrast
          : contrast // ignore: cast_nullable_to_non_nullable
              as double,
      smoothness: null == smoothness
          ? _value.smoothness
          : smoothness // ignore: cast_nullable_to_non_nullable
              as double,
      lineup: null == lineup
          ? _value.lineup
          : lineup // ignore: cast_nullable_to_non_nullable
              as bool,
      emphasiseSide: null == emphasiseSide
          ? _value.emphasiseSide
          : emphasiseSide // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$StyleSettingsImplCopyWith<$Res>
    implements $StyleSettingsCopyWith<$Res> {
  factory _$$StyleSettingsImplCopyWith(
          _$StyleSettingsImpl value, $Res Function(_$StyleSettingsImpl) then) =
      __$$StyleSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {FadeStyle fadeStyle,
      double height,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide});
}

/// @nodoc
class __$$StyleSettingsImplCopyWithImpl<$Res>
    extends _$StyleSettingsCopyWithImpl<$Res, _$StyleSettingsImpl>
    implements _$$StyleSettingsImplCopyWith<$Res> {
  __$$StyleSettingsImplCopyWithImpl(
      _$StyleSettingsImpl _value, $Res Function(_$StyleSettingsImpl) _then)
      : super(_value, _then);

  /// Create a copy of StyleSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fadeStyle = null,
    Object? height = null,
    Object? contrast = null,
    Object? smoothness = null,
    Object? lineup = null,
    Object? emphasiseSide = null,
  }) {
    return _then(_$StyleSettingsImpl(
      fadeStyle: null == fadeStyle
          ? _value.fadeStyle
          : fadeStyle // ignore: cast_nullable_to_non_nullable
              as FadeStyle,
      height: null == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double,
      contrast: null == contrast
          ? _value.contrast
          : contrast // ignore: cast_nullable_to_non_nullable
              as double,
      smoothness: null == smoothness
          ? _value.smoothness
          : smoothness // ignore: cast_nullable_to_non_nullable
              as double,
      lineup: null == lineup
          ? _value.lineup
          : lineup // ignore: cast_nullable_to_non_nullable
              as bool,
      emphasiseSide: null == emphasiseSide
          ? _value.emphasiseSide
          : emphasiseSide // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$StyleSettingsImpl implements _StyleSettings {
  const _$StyleSettingsImpl(
      {this.fadeStyle = FadeStyle.mid,
      this.height = 60.0,
      this.contrast = 40.0,
      this.smoothness = 0.7,
      this.lineup = false,
      this.emphasiseSide = false});

  factory _$StyleSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$StyleSettingsImplFromJson(json);

  @override
  @JsonKey()
  final FadeStyle fadeStyle;
  @override
  @JsonKey()
  final double height;
  @override
  @JsonKey()
  final double contrast;
  @override
  @JsonKey()
  final double smoothness;
  @override
  @JsonKey()
  final bool lineup;
  @override
  @JsonKey()
  final bool emphasiseSide;

  @override
  String toString() {
    return 'StyleSettings(fadeStyle: $fadeStyle, height: $height, contrast: $contrast, smoothness: $smoothness, lineup: $lineup, emphasiseSide: $emphasiseSide)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StyleSettingsImpl &&
            (identical(other.fadeStyle, fadeStyle) ||
                other.fadeStyle == fadeStyle) &&
            (identical(other.height, height) || other.height == height) &&
            (identical(other.contrast, contrast) ||
                other.contrast == contrast) &&
            (identical(other.smoothness, smoothness) ||
                other.smoothness == smoothness) &&
            (identical(other.lineup, lineup) || other.lineup == lineup) &&
            (identical(other.emphasiseSide, emphasiseSide) ||
                other.emphasiseSide == emphasiseSide));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, fadeStyle, height, contrast,
      smoothness, lineup, emphasiseSide);

  /// Create a copy of StyleSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StyleSettingsImplCopyWith<_$StyleSettingsImpl> get copyWith =>
      __$$StyleSettingsImplCopyWithImpl<_$StyleSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StyleSettingsImplToJson(
      this,
    );
  }
}

abstract class _StyleSettings implements StyleSettings {
  const factory _StyleSettings(
      {final FadeStyle fadeStyle,
      final double height,
      final double contrast,
      final double smoothness,
      final bool lineup,
      final bool emphasiseSide}) = _$StyleSettingsImpl;

  factory _StyleSettings.fromJson(Map<String, dynamic> json) =
      _$StyleSettingsImpl.fromJson;

  @override
  FadeStyle get fadeStyle;
  @override
  double get height;
  @override
  double get contrast;
  @override
  double get smoothness;
  @override
  bool get lineup;
  @override
  bool get emphasiseSide;

  /// Create a copy of StyleSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StyleSettingsImplCopyWith<_$StyleSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PreviewState _$PreviewStateFromJson(Map<String, dynamic> json) {
  return _PreviewState.fromJson(json);
}

/// @nodoc
mixin _$PreviewState {
  String? get imagePath => throw _privateConstructorUsedError;
  String? get maskPath => throw _privateConstructorUsedError;
  @JsonKey(includeFromJson: false, includeToJson: false)
  Uint8List? get imageBytes => throw _privateConstructorUsedError;
  StyleSettings get styleSettings => throw _privateConstructorUsedError;
  bool get isProcessing => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  DateTime? get lastUpdateTime => throw _privateConstructorUsedError;

  /// Serializes this PreviewState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PreviewState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PreviewStateCopyWith<PreviewState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PreviewStateCopyWith<$Res> {
  factory $PreviewStateCopyWith(
          PreviewState value, $Res Function(PreviewState) then) =
      _$PreviewStateCopyWithImpl<$Res, PreviewState>;
  @useResult
  $Res call(
      {String? imagePath,
      String? maskPath,
      @JsonKey(includeFromJson: false, includeToJson: false)
      Uint8List? imageBytes,
      StyleSettings styleSettings,
      bool isProcessing,
      String? error,
      DateTime? lastUpdateTime});

  $StyleSettingsCopyWith<$Res> get styleSettings;
}

/// @nodoc
class _$PreviewStateCopyWithImpl<$Res, $Val extends PreviewState>
    implements $PreviewStateCopyWith<$Res> {
  _$PreviewStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PreviewState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? imagePath = freezed,
    Object? maskPath = freezed,
    Object? imageBytes = freezed,
    Object? styleSettings = null,
    Object? isProcessing = null,
    Object? error = freezed,
    Object? lastUpdateTime = freezed,
  }) {
    return _then(_value.copyWith(
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      maskPath: freezed == maskPath
          ? _value.maskPath
          : maskPath // ignore: cast_nullable_to_non_nullable
              as String?,
      imageBytes: freezed == imageBytes
          ? _value.imageBytes
          : imageBytes // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      styleSettings: null == styleSettings
          ? _value.styleSettings
          : styleSettings // ignore: cast_nullable_to_non_nullable
              as StyleSettings,
      isProcessing: null == isProcessing
          ? _value.isProcessing
          : isProcessing // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      lastUpdateTime: freezed == lastUpdateTime
          ? _value.lastUpdateTime
          : lastUpdateTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of PreviewState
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
abstract class _$$PreviewStateImplCopyWith<$Res>
    implements $PreviewStateCopyWith<$Res> {
  factory _$$PreviewStateImplCopyWith(
          _$PreviewStateImpl value, $Res Function(_$PreviewStateImpl) then) =
      __$$PreviewStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? imagePath,
      String? maskPath,
      @JsonKey(includeFromJson: false, includeToJson: false)
      Uint8List? imageBytes,
      StyleSettings styleSettings,
      bool isProcessing,
      String? error,
      DateTime? lastUpdateTime});

  @override
  $StyleSettingsCopyWith<$Res> get styleSettings;
}

/// @nodoc
class __$$PreviewStateImplCopyWithImpl<$Res>
    extends _$PreviewStateCopyWithImpl<$Res, _$PreviewStateImpl>
    implements _$$PreviewStateImplCopyWith<$Res> {
  __$$PreviewStateImplCopyWithImpl(
      _$PreviewStateImpl _value, $Res Function(_$PreviewStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of PreviewState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? imagePath = freezed,
    Object? maskPath = freezed,
    Object? imageBytes = freezed,
    Object? styleSettings = null,
    Object? isProcessing = null,
    Object? error = freezed,
    Object? lastUpdateTime = freezed,
  }) {
    return _then(_$PreviewStateImpl(
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      maskPath: freezed == maskPath
          ? _value.maskPath
          : maskPath // ignore: cast_nullable_to_non_nullable
              as String?,
      imageBytes: freezed == imageBytes
          ? _value.imageBytes
          : imageBytes // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      styleSettings: null == styleSettings
          ? _value.styleSettings
          : styleSettings // ignore: cast_nullable_to_non_nullable
              as StyleSettings,
      isProcessing: null == isProcessing
          ? _value.isProcessing
          : isProcessing // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      lastUpdateTime: freezed == lastUpdateTime
          ? _value.lastUpdateTime
          : lastUpdateTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PreviewStateImpl implements _PreviewState {
  const _$PreviewStateImpl(
      {this.imagePath,
      this.maskPath,
      @JsonKey(includeFromJson: false, includeToJson: false) this.imageBytes,
      this.styleSettings = const StyleSettings(),
      this.isProcessing = false,
      this.error,
      this.lastUpdateTime});

  factory _$PreviewStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$PreviewStateImplFromJson(json);

  @override
  final String? imagePath;
  @override
  final String? maskPath;
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Uint8List? imageBytes;
  @override
  @JsonKey()
  final StyleSettings styleSettings;
  @override
  @JsonKey()
  final bool isProcessing;
  @override
  final String? error;
  @override
  final DateTime? lastUpdateTime;

  @override
  String toString() {
    return 'PreviewState(imagePath: $imagePath, maskPath: $maskPath, imageBytes: $imageBytes, styleSettings: $styleSettings, isProcessing: $isProcessing, error: $error, lastUpdateTime: $lastUpdateTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PreviewStateImpl &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.maskPath, maskPath) ||
                other.maskPath == maskPath) &&
            const DeepCollectionEquality()
                .equals(other.imageBytes, imageBytes) &&
            (identical(other.styleSettings, styleSettings) ||
                other.styleSettings == styleSettings) &&
            (identical(other.isProcessing, isProcessing) ||
                other.isProcessing == isProcessing) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.lastUpdateTime, lastUpdateTime) ||
                other.lastUpdateTime == lastUpdateTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      imagePath,
      maskPath,
      const DeepCollectionEquality().hash(imageBytes),
      styleSettings,
      isProcessing,
      error,
      lastUpdateTime);

  /// Create a copy of PreviewState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PreviewStateImplCopyWith<_$PreviewStateImpl> get copyWith =>
      __$$PreviewStateImplCopyWithImpl<_$PreviewStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PreviewStateImplToJson(
      this,
    );
  }
}

abstract class _PreviewState implements PreviewState {
  const factory _PreviewState(
      {final String? imagePath,
      final String? maskPath,
      @JsonKey(includeFromJson: false, includeToJson: false)
      final Uint8List? imageBytes,
      final StyleSettings styleSettings,
      final bool isProcessing,
      final String? error,
      final DateTime? lastUpdateTime}) = _$PreviewStateImpl;

  factory _PreviewState.fromJson(Map<String, dynamic> json) =
      _$PreviewStateImpl.fromJson;

  @override
  String? get imagePath;
  @override
  String? get maskPath;
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  Uint8List? get imageBytes;
  @override
  StyleSettings get styleSettings;
  @override
  bool get isProcessing;
  @override
  String? get error;
  @override
  DateTime? get lastUpdateTime;

  /// Create a copy of PreviewState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PreviewStateImplCopyWith<_$PreviewStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
