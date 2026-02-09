// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_forecast.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyForecastDay _$DailyForecastDayFromJson(Map<String, dynamic> json) =>
    _DailyForecastDay(
      date: json['date'] as String,
      temperatureMin: (json['temperature_min'] as num).toDouble(),
      temperatureMax: (json['temperature_max'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      humidity: (json['humidity'] as num).toDouble(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
    );

Map<String, dynamic> _$DailyForecastDayToJson(_DailyForecastDay instance) =>
    <String, dynamic>{
      'date': instance.date,
      'temperature_min': instance.temperatureMin,
      'temperature_max': instance.temperatureMax,
      'weather_code': instance.weatherCode,
      'humidity': instance.humidity,
      'wind_speed': instance.windSpeed,
    };

_DailyForecastResponse _$DailyForecastResponseFromJson(
  Map<String, dynamic> json,
) => _DailyForecastResponse(
  daily: (json['daily'] as List<dynamic>)
      .map((e) => DailyForecastDay.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DailyForecastResponseToJson(
  _DailyForecastResponse instance,
) => <String, dynamic>{'daily': instance.daily};
