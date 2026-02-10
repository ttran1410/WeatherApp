import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/controllers/hourly_forecast_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/models/hourly_forecast.dart';
import 'package:frontend/services/api_client.dart';

class FakeHourlyForecastSuccess implements HourlyForecastApi {
  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) async {
    return HourlyForecastResponse(
      hourly: [
        HourlyForecastPoint(
          time: DateTime(2026, 2, 9, 12),
          temperature: 10,
          weatherCode: 3,
          precipitationProbability: 20,
          windSpeed: 4,
          isDay: 1,
        ),
      ],
    );
  }
}

class FakeHourlyForecastError implements HourlyForecastApi {
  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) async {
    throw Exception('fail');
  }
}

class FakeHourlyForecastDelayed implements HourlyForecastApi {
  FakeHourlyForecastDelayed(this.completer);

  final Completer<HourlyForecastResponse> completer;

  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) {
    return completer.future;
  }
}

void main() {
  const city = CitySuggestion(
    id: 1,
    name: 'London',
    country: 'UK',
    admin1: 'England',
    latitude: 51.5,
    longitude: -0.1,
  );

  test('loadForCity stores forecast and lastUpdated on success', () async {
    final controller = HourlyForecastController(api: FakeHourlyForecastSuccess());

    await controller.loadForCity(city);

    expect(controller.forecast, isNotNull);
    expect(controller.forecast!.hourly, hasLength(1));
    expect(controller.isLoading, isFalse);
    expect(controller.errorMessage, isNull);
    expect(controller.lastUpdated, isNotNull);
  });

  test('loadForCity sets error on failure', () async {
    final controller = HourlyForecastController(api: FakeHourlyForecastError());

    await controller.loadForCity(city);

    expect(controller.forecast, isNull);
    expect(controller.isLoading, isFalse);
    expect(controller.errorMessage, 'Unable to load hourly forecast');
  });

  test('clear resets state and ignores stale request completion', () async {
    final completer = Completer<HourlyForecastResponse>();
    final controller = HourlyForecastController(api: FakeHourlyForecastDelayed(completer));

    final load = controller.loadForCity(city);
    controller.clear();

    completer.complete(
      HourlyForecastResponse(
        hourly: [
          HourlyForecastPoint(
            time: DateTime(2026, 2, 9, 12),
            temperature: 10,
            weatherCode: 3,
            precipitationProbability: 20,
            windSpeed: 4,
            isDay: 1,
          ),
        ],
      ),
    );
    await load;

    expect(controller.forecast, isNull);
    expect(controller.errorMessage, isNull);
    expect(controller.isLoading, isFalse);
    expect(controller.lastUpdated, isNull);
  });
}
