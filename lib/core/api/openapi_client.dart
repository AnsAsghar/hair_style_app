import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:retrofit/retrofit.dart';

part 'openapi_client.g.dart';

// Retrofit client generated from docs/openapi.yaml

@RestApi()
abstract class OpenApiClient {
  factory OpenApiClient(Dio dio, {String baseUrl}) = _OpenApiClient;

  @POST('/render-hq')
  Future<RenderHQResponse> renderHQ(@Body() RenderHQRequest body);

  @POST('/barber-card')
  Future<BarberCardResponse> barberCard(@Body() BarberCardRequest body);
}

enum Quality {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high
}

@JsonSerializable()
class RenderHQRequest {
  const RenderHQRequest({
    required this.image,
    required this.mask,
    required this.prompt,
    this.quality = Quality.low,
    this.size = 1024,
  });

  final String image;
  final String mask;
  final String prompt;
  final Quality quality;
  final int size;

  factory RenderHQRequest.fromJson(Map<String, dynamic> json) =>
      _$RenderHQRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RenderHQRequestToJson(this);
}

@JsonSerializable()
class RenderHQResponse {
  const RenderHQResponse({
    required this.resultImage,
    this.fromCache = false,
    required this.jobId,
  });

  final String resultImage;
  final bool fromCache;
  final String jobId;

  factory RenderHQResponse.fromJson(Map<String, dynamic> json) =>
      _$RenderHQResponseFromJson(json);
  Map<String, dynamic> toJson() => _$RenderHQResponseToJson(this);
}

@JsonSerializable()
class BarberCardRequest {
  const BarberCardRequest({
    required this.fade,
    required this.height,
    required this.contrast,
    required this.smoothness,
    required this.lineup,
  });

  final String fade;
  final int height;
  final int contrast;
  final int smoothness;
  final bool lineup;

  factory BarberCardRequest.fromJson(Map<String, dynamic> json) =>
      _$BarberCardRequestFromJson(json);
  Map<String, dynamic> toJson() => _$BarberCardRequestToJson(this);
}

@JsonSerializable()
class BarberCardResponse {
  const BarberCardResponse({
    required this.guardStart,
    required this.guardEnd,
    required this.heightLabel,
    required this.summary,
  });

  final String guardStart;
  final String guardEnd;
  final String heightLabel;
  final String summary;

  factory BarberCardResponse.fromJson(Map<String, dynamic> json) =>
      _$BarberCardResponseFromJson(json);
  Map<String, dynamic> toJson() => _$BarberCardResponseToJson(this);
}
