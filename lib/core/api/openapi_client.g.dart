// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'openapi_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RenderHQRequest _$RenderHQRequestFromJson(Map<String, dynamic> json) =>
    RenderHQRequest(
      image: json['image'] as String,
      mask: json['mask'] as String,
      prompt: json['prompt'] as String,
      quality:
          $enumDecodeNullable(_$QualityEnumMap, json['quality']) ?? Quality.low,
      size: (json['size'] as num?)?.toInt() ?? 1024,
    );

Map<String, dynamic> _$RenderHQRequestToJson(RenderHQRequest instance) =>
    <String, dynamic>{
      'image': instance.image,
      'mask': instance.mask,
      'prompt': instance.prompt,
      'quality': _$QualityEnumMap[instance.quality]!,
      'size': instance.size,
    };

const _$QualityEnumMap = {
  Quality.low: 'low',
  Quality.medium: 'medium',
  Quality.high: 'high',
};

RenderHQResponse _$RenderHQResponseFromJson(Map<String, dynamic> json) =>
    RenderHQResponse(
      resultImage: json['resultImage'] as String,
      fromCache: json['fromCache'] as bool? ?? false,
      jobId: json['jobId'] as String,
    );

Map<String, dynamic> _$RenderHQResponseToJson(RenderHQResponse instance) =>
    <String, dynamic>{
      'resultImage': instance.resultImage,
      'fromCache': instance.fromCache,
      'jobId': instance.jobId,
    };

BarberCardRequest _$BarberCardRequestFromJson(Map<String, dynamic> json) =>
    BarberCardRequest(
      fade: json['fade'] as String,
      height: (json['height'] as num).toInt(),
      contrast: (json['contrast'] as num).toInt(),
      smoothness: (json['smoothness'] as num).toInt(),
      lineup: json['lineup'] as bool,
    );

Map<String, dynamic> _$BarberCardRequestToJson(BarberCardRequest instance) =>
    <String, dynamic>{
      'fade': instance.fade,
      'height': instance.height,
      'contrast': instance.contrast,
      'smoothness': instance.smoothness,
      'lineup': instance.lineup,
    };

BarberCardResponse _$BarberCardResponseFromJson(Map<String, dynamic> json) =>
    BarberCardResponse(
      guardStart: json['guardStart'] as String,
      guardEnd: json['guardEnd'] as String,
      heightLabel: json['heightLabel'] as String,
      summary: json['summary'] as String,
    );

Map<String, dynamic> _$BarberCardResponseToJson(BarberCardResponse instance) =>
    <String, dynamic>{
      'guardStart': instance.guardStart,
      'guardEnd': instance.guardEnd,
      'heightLabel': instance.heightLabel,
      'summary': instance.summary,
    };

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element

class _OpenApiClient implements OpenApiClient {
  _OpenApiClient(
    this._dio, {
    this.baseUrl,
    this.errorLogger,
  });

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<RenderHQResponse> renderHQ(RenderHQRequest body) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<RenderHQResponse>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
        .compose(
          _dio.options,
          '/render-hq',
          queryParameters: queryParameters,
          data: _data,
        )
        .copyWith(
            baseUrl: _combineBaseUrls(
          _dio.options.baseUrl,
          baseUrl,
        )));
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late RenderHQResponse _value;
    try {
      _value = RenderHQResponse.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options);
      rethrow;
    }
    return _value;
  }

  @override
  Future<BarberCardResponse> barberCard(BarberCardRequest body) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<BarberCardResponse>(Options(
      method: 'POST',
      headers: _headers,
      extra: _extra,
    )
        .compose(
          _dio.options,
          '/barber-card',
          queryParameters: queryParameters,
          data: _data,
        )
        .copyWith(
            baseUrl: _combineBaseUrls(
          _dio.options.baseUrl,
          baseUrl,
        )));
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late BarberCardResponse _value;
    try {
      _value = BarberCardResponse.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options);
      rethrow;
    }
    return _value;
  }

  RequestOptions _setStreamType<T>(RequestOptions requestOptions) {
    if (T != dynamic &&
        !(requestOptions.responseType == ResponseType.bytes ||
            requestOptions.responseType == ResponseType.stream)) {
      if (T == String) {
        requestOptions.responseType = ResponseType.plain;
      } else {
        requestOptions.responseType = ResponseType.json;
      }
    }
    return requestOptions;
  }

  String _combineBaseUrls(
    String dioBaseUrl,
    String? baseUrl,
  ) {
    if (baseUrl == null || baseUrl.trim().isEmpty) {
      return dioBaseUrl;
    }

    final url = Uri.parse(baseUrl);

    if (url.isAbsolute) {
      return url.toString();
    }

    return Uri.parse(dioBaseUrl).resolveUri(url).toString();
  }
}
