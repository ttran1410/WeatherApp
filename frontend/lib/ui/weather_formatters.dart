class WeatherFormatters {
  const WeatherFormatters._();

  static String formatTemperature(double value) {
    return '${_formatInteger(value)}°';
  }

  static String formatTemperatureSemantics(double value) {
    return '${_formatInteger(value)} degrees';
  }

  static String formatWindSpeed(double value) {
    return '${_formatInteger(value)} m/s';
  }

  static String formatWindSpeedSemantics(double value) {
    return 'Wind speed ${_formatInteger(value)} meters per second';
  }

  static String formatHumidity(double value) {
    return '${_formatInteger(value)}%';
  }

  static String formatHumiditySemantics(double value) {
    return 'Humidity ${_formatInteger(value)} percent';
  }

  static String formatWindDirection(double value) {
    return '${_formatInteger(value)}°';
  }

  static String formatWindDirectionSemantics(double value) {
    return 'Wind direction ${_formatInteger(value)} degrees';
  }

  static String formatPrecipProbability(double value) {
    return '${_formatInteger(value)}%';
  }

  static String _formatInteger(double value) {
    return value.toStringAsFixed(0);
  }
}
