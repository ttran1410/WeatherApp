import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controllers/daily_forecast_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/models/daily_forecast.dart';
import 'package:frontend/screens/search_screen.dart';
import 'package:frontend/services/api_client.dart';

class FakeDailyForecastApi implements DailyForecastApi {
  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return DailyForecastResponse(
      daily: [
        DailyForecastDay(
          date: '2026-02-09',
          temperatureMin: 10.0,
          temperatureMax: 15.0,
          weatherCode: 1,
          humidity: 80.0,
          windSpeed: 5.0,
        ),
      ],
    );
  }
}

void main() {
  testWidgets('Daily forecast controller loads and exposes forecast', (WidgetTester tester) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = CitySuggestion(
      id: 1,
      name: 'London',
      country: 'UK',
      admin1: 'England',
      latitude: 51.5,
      longitude: -0.1,
    );

    await tester.runAsync(() async {
      await controller.loadForCity(city);
      expect(controller.forecast, isNotNull);
      expect(controller.forecast!.daily.first.date, '2026-02-09');
      expect(controller.forecast!.daily.first.temperatureMin, 10.0);
      expect(controller.forecast!.daily.first.temperatureMax, 15.0);
      expect(controller.forecast!.daily.first.weatherCode, 1);
      expect(controller.forecast!.daily.first.humidity, 80.0);
      expect(controller.forecast!.daily.first.windSpeed, 5.0);
    });
  });
}
