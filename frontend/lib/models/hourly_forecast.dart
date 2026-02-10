class HourlyForecastPoint {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double precipitationProbability;
  final double windSpeed;
  final int isDay;

  const HourlyForecastPoint({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.windSpeed,
    required this.isDay,
  });

  factory HourlyForecastPoint.fromJson(Map<String, dynamic> json) {
    return HourlyForecastPoint(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      precipitationProbability: (json['precipitation_probability'] as num).toDouble(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      isDay: (json['is_day'] as num).toInt(),
    );
  }
}

class HourlyForecastResponse {
  final List<HourlyForecastPoint> hourly;

  const HourlyForecastResponse({required this.hourly});

  factory HourlyForecastResponse.fromJson(Map<String, dynamic> json) {
    final hourlyRaw = json['hourly'];
    if (hourlyRaw is! List) {
      throw const FormatException('Hourly forecast field is not a List');
    }

    final hourly = hourlyRaw
        .cast<Map<String, dynamic>>()
        .map(HourlyForecastPoint.fromJson)
        .toList();

    return HourlyForecastResponse(hourly: hourly);
  }
}
