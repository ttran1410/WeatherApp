import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/ui/weather_formatters.dart';

void main() {
  test('formats temperature as nearest integer with degree symbol', () {
    expect(WeatherFormatters.formatTemperature(10.5), '11°');
    expect(WeatherFormatters.formatTemperature(-13.7), '-14°');
  });

  test('formats temperature semantics as nearest integer degrees', () {
    expect(WeatherFormatters.formatTemperatureSemantics(10.5), '11 degrees');
    expect(WeatherFormatters.formatTemperatureSemantics(-13.7), '-14 degrees');
  });

  test('formats wind speed as nearest integer', () {
    expect(WeatherFormatters.formatWindSpeed(9.44), '9 m/s');
    expect(WeatherFormatters.formatWindSpeed(-3.6), '-4 m/s');
  });

  test('formats humidity, wind direction, and precipitation as whole numbers', () {
    expect(WeatherFormatters.formatHumidity(79.6), '80%');
    expect(WeatherFormatters.formatWindDirection(105.6), '106°');
    expect(WeatherFormatters.formatPrecipProbability(24.6), '25%');
  });
}
