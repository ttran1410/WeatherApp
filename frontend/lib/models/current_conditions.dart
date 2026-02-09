class CurrentConditions {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double windSpeed;
  final double windDirection;
  final double? humidity;
  final int? isDay;

  const CurrentConditions({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
    required this.windDirection,
    this.humidity,
    this.isDay,
  });

  factory CurrentConditions.fromJson(Map<String, dynamic> json) {
    final humidityValue = json['humidity'];
    final isDayValue = json['is_day'];
    return CurrentConditions(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      windDirection: (json['wind_direction'] as num).toDouble(),
      humidity: humidityValue == null ? null : (humidityValue as num).toDouble(),
      isDay: isDayValue == null ? null : (isDayValue as num).toInt(),
    );
  }
}