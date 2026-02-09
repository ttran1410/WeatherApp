import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_forecast.freezed.dart';
part 'daily_forecast.g.dart';

@freezed
abstract class DailyForecastDay with _$DailyForecastDay {
  const factory DailyForecastDay({
    required String date,
    @JsonKey(name: 'temperature_min') required double temperatureMin,
    @JsonKey(name: 'temperature_max') required double temperatureMax,
    @JsonKey(name: 'weather_code') required int weatherCode,
    required double humidity,
    @JsonKey(name: 'wind_speed') required double windSpeed,
  }) = _DailyForecastDay;

  factory DailyForecastDay.fromJson(Map<String, dynamic> json) => _$DailyForecastDayFromJson(json);
}

@freezed
abstract class DailyForecastResponse with _$DailyForecastResponse {
  const factory DailyForecastResponse({
    required List<DailyForecastDay> daily,
  }) = _DailyForecastResponse;

  factory DailyForecastResponse.fromJson(Map<String, dynamic> json) => _$DailyForecastResponseFromJson(json);
}
