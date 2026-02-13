import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/controllers/current_conditions_controller.dart';
import 'package:frontend/controllers/hourly_forecast_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/models/current_conditions.dart';
import 'package:frontend/models/hourly_forecast.dart';
import 'package:frontend/services/api_client.dart';
import 'package:frontend/ui/hourly_forecast_section.dart';

class FakeHourlyForecastApi implements HourlyForecastApi {
  FakeHourlyForecastApi(this.response);

  final HourlyForecastResponse response;
  int callCount = 0;

  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) async {
    callCount++;
    return response;
  }
}

class FakeDelayedHourlyForecastApi implements HourlyForecastApi {
  FakeDelayedHourlyForecastApi(this.completer);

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

class FakeFailingHourlyForecastApi implements HourlyForecastApi {
  int callCount = 0;

  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) async {
    callCount++;
    throw Exception('fail');
  }
}

class FakeCurrentConditionsApi implements CurrentConditionsApi {
  FakeCurrentConditionsApi(this.result);

  final CurrentConditions result;

  @override
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return result;
  }
}

CitySuggestion _city() => const CitySuggestion(
  id: 1,
  name: 'London',
  country: 'UK',
  admin1: 'England',
  latitude: 51.5,
  longitude: -0.1,
);

HourlyForecastPoint _point({
  required DateTime time,
  required double temperature,
  required double precipitationProbability,
  int weatherCode = 3,
  double windSpeed = 4,
  int isDay = 1,
}) {
  return HourlyForecastPoint(
    time: time,
    temperature: temperature,
    weatherCode: weatherCode,
    precipitationProbability: precipitationProbability,
    windSpeed: windSpeed,
    isDay: isDay,
  );
}

Future<void> _pumpSection(
  WidgetTester tester, {
  required HourlyForecastController controller,
  CurrentConditionsController? currentConditionsController,
  required CitySuggestion city,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: HourlyForecastSection(
          controller: controller,
          currentConditionsController: currentConditionsController,
          selectedCity: city,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows loading skeleton while hourly forecast is loading', (
    tester,
  ) async {
    final completer = Completer<HourlyForecastResponse>();
    final controller = HourlyForecastController(
      api: FakeDelayedHourlyForecastApi(completer),
    );
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    controller.loadForCity(city);
    await tester.pump();

    expect(find.byKey(const Key('hourly-forecast-loading')), findsOneWidget);

    completer.complete(const HourlyForecastResponse(hourly: []));
    await tester.pump();
    await tester.pumpAndSettle();
  });

  testWidgets('shows error with retry button on failure', (tester) async {
    final api = FakeFailingHourlyForecastApi();
    final controller = HourlyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hourly-forecast-error')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-retry')), findsOneWidget);

    await tester.tap(find.byKey(const Key('hourly-forecast-retry')));
    await tester.pumpAndSettle();

    expect(api.callCount, 2);
  });

  testWidgets('shows empty state when no hourly points are returned', (
    tester,
  ) async {
    final api = FakeHourlyForecastApi(const HourlyForecastResponse(hourly: []));
    final controller = HourlyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hourly-forecast-empty')), findsOneWidget);
  });

  testWidgets('shows timeline cards and updated timestamp on success', (
    tester,
  ) async {
    final now = DateTime.now();
    final api = FakeHourlyForecastApi(
      HourlyForecastResponse(
        hourly: [
          _point(
            time: now.subtract(const Duration(minutes: 5)),
            temperature: 11,
            precipitationProbability: 0,
          ),
          _point(
            time: now.add(const Duration(hours: 1)),
            temperature: 12,
            precipitationProbability: 25,
          ),
        ],
      ),
    );
    final controller = HourlyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hourly-forecast-data')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-header')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-updated')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-timeline')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-list')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-prev')), findsNothing);
    expect(find.byKey(const Key('hourly-forecast-next')), findsNothing);
    expect(find.byKey(const Key('hourly-forecast-card-0')), findsOneWidget);
    expect(find.byKey(const Key('hourly-forecast-card-1')), findsOneWidget);
    expect(
      find.byKey(const Key('hourly-forecast-weather-icon-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('hourly-forecast-weather-icon-1')),
      findsOneWidget,
    );
  });

  testWidgets(
    'shows one Now badge at index 0 when current conditions are available',
    (tester) async {
      final now = DateTime.now();
      final api = FakeHourlyForecastApi(
        HourlyForecastResponse(
          hourly: [
            _point(
              time: now.add(const Duration(hours: 2)),
              temperature: 14,
              precipitationProbability: 0,
            ),
            _point(
              time: now.subtract(const Duration(minutes: 10)),
              temperature: 11,
              precipitationProbability: 0,
            ),
            _point(
              time: now.add(const Duration(minutes: 40)),
              temperature: 12,
              precipitationProbability: 0,
            ),
          ],
        ),
      );
      final controller = HourlyForecastController(api: api);
      final currentController = CurrentConditionsController(
        api: FakeCurrentConditionsApi(
          CurrentConditions(
            time: now,
            temperature: 9.6,
            weatherCode: 3,
            windSpeed: 4.2,
            windDirection: 180,
            humidity: 60,
            isDay: 1,
          ),
        ),
      );
      final city = _city();

      await _pumpSection(
        tester,
        controller: controller,
        currentConditionsController: currentController,
        city: city,
      );

      await tester.runAsync(() async {
        await currentController.loadForCity(city);
        await controller.loadForCity(city);
      });
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('hourly-forecast-now-badge-0')),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('hourly-forecast-now-badge-');
        }),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('hourly-forecast-now-badge-1')),
        findsNothing,
      );
      expect(find.text('Now'), findsOneWidget);
      expect(find.text('10°'), findsOneWidget);
    },
  );

  testWidgets(
    'does not show Now badge when current conditions are unavailable',
    (tester) async {
      final api = FakeHourlyForecastApi(
        HourlyForecastResponse(
          hourly: [
            _point(
              time: DateTime(2026, 2, 10, 12),
              temperature: 11,
              precipitationProbability: 0,
            ),
            _point(
              time: DateTime(2026, 2, 10, 13),
              temperature: 12,
              precipitationProbability: 0,
            ),
          ],
        ),
      );
      final controller = HourlyForecastController(api: api);
      final city = _city();

      await _pumpSection(tester, controller: controller, city: city);

      await tester.runAsync(() async {
        await controller.loadForCity(city);
      });
      await tester.pumpAndSettle();

      expect(find.text('Now'), findsNothing);
      expect(
        find.byKey(const Key('hourly-forecast-now-badge-0')),
        findsNothing,
      );
      expect(find.text('12:00'), findsOneWidget);
    },
  );

  testWidgets(
    'shows precipitation chip only when probability is greater than zero',
    (tester) async {
      final now = DateTime.now();
      final api = FakeHourlyForecastApi(
        HourlyForecastResponse(
          hourly: [
            _point(
              time: now.subtract(const Duration(minutes: 5)),
              temperature: 11,
              precipitationProbability: 0,
            ),
            _point(
              time: now.add(const Duration(hours: 1)),
              temperature: 12,
              precipitationProbability: 25,
            ),
          ],
        ),
      );
      final controller = HourlyForecastController(api: api);
      final city = _city();

      await _pumpSection(tester, controller: controller, city: city);

      await tester.runAsync(() async {
        await controller.loadForCity(city);
      });
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('hourly-forecast-precip-0')), findsNothing);
      expect(find.byKey(const Key('hourly-forecast-precip-1')), findsOneWidget);
      expect(
        find.byKey(const Key('hourly-forecast-precip-icon-1')),
        findsOneWidget,
      );
    },
  );

  testWidgets('desktop view keeps timeline arrows hidden until hover', (
    tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
    await tester.binding.setSurfaceSize(const Size(1280, 900));

    final now = DateTime.now();
    final points = List.generate(
      8,
      (index) => _point(
        time: now.add(Duration(hours: index)),
        temperature: 10 + index.toDouble(),
        precipitationProbability: index.isEven ? 0 : 20,
      ),
    );
    final api = FakeHourlyForecastApi(HourlyForecastResponse(hourly: points));
    final controller = HourlyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hourly-forecast-prev')), findsNothing);
    expect(find.byKey(const Key('hourly-forecast-next')), findsNothing);
  });

  testWidgets('timeline remains horizontally swipeable on mobile', (
    tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
    await tester.binding.setSurfaceSize(const Size(420, 900));

    final now = DateTime.now();
    final points = List.generate(
      8,
      (index) => _point(
        time: now.add(Duration(hours: index)),
        temperature: 10 + index.toDouble(),
        precipitationProbability: index.isEven ? 0 : 20,
      ),
    );
    final api = FakeHourlyForecastApi(HourlyForecastResponse(hourly: points));
    final controller = HourlyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hourly-forecast-prev')), findsNothing);
    expect(find.byKey(const Key('hourly-forecast-next')), findsNothing);
    expect(find.byKey(const Key('hourly-forecast-card-7')), findsNothing);

    await tester.drag(
      find.byKey(const Key('hourly-forecast-list')),
      const Offset(-700, 0),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hourly-forecast-card-7')), findsOneWidget);
  });

  testWidgets('non-now hourly cards use 24-hour time labels', (tester) async {
    final api = FakeHourlyForecastApi(
      HourlyForecastResponse(
        hourly: [
          _point(
            time: DateTime(2026, 2, 10, 12),
            temperature: 11,
            precipitationProbability: 0,
          ),
          _point(
            time: DateTime(2026, 2, 10, 13),
            temperature: 12,
            precipitationProbability: 0,
          ),
        ],
      ),
    );
    final controller = HourlyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.text('13:00'), findsOneWidget);
    expect(find.text('1:00 PM'), findsNothing);
    expect(find.text('1:00 AM'), findsNothing);
  });

  testWidgets('replacing hourly controller instance keeps section reactive', (
    tester,
  ) async {
    final city = _city();
    final firstController = HourlyForecastController(
      api: FakeHourlyForecastApi(
        HourlyForecastResponse(
          hourly: [
            _point(
              time: DateTime(2026, 2, 10, 12),
              temperature: 11,
              precipitationProbability: 0,
            ),
          ],
        ),
      ),
    );
    final secondController = HourlyForecastController(
      api: FakeHourlyForecastApi(
        HourlyForecastResponse(
          hourly: [
            _point(
              time: DateTime(2026, 2, 10, 13),
              temperature: 22,
              precipitationProbability: 0,
            ),
          ],
        ),
      ),
    );

    await _pumpSection(tester, controller: firstController, city: city);
    await tester.runAsync(() async {
      await firstController.loadForCity(city);
    });
    await tester.pumpAndSettle();
    expect(find.text('11°'), findsOneWidget);

    await _pumpSection(tester, controller: secondController, city: city);
    await tester.runAsync(() async {
      await secondController.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.text('22°'), findsOneWidget);
    expect(find.text('11°'), findsNothing);
  });

  testWidgets(
    'replacing current conditions controller updates now badge notifications',
    (tester) async {
      final city = _city();
      final hourlyController = HourlyForecastController(
        api: FakeHourlyForecastApi(
          HourlyForecastResponse(
            hourly: [
              _point(
                time: DateTime(2026, 2, 10, 12),
                temperature: 11,
                precipitationProbability: 0,
              ),
              _point(
                time: DateTime(2026, 2, 10, 13),
                temperature: 12,
                precipitationProbability: 0,
              ),
            ],
          ),
        ),
      );
      final firstCurrentController = CurrentConditionsController(
        api: FakeCurrentConditionsApi(
          CurrentConditions(
            time: DateTime(2026, 2, 10, 11, 45),
            temperature: 8,
            weatherCode: 3,
            windSpeed: 4.2,
            windDirection: 180,
            humidity: 60,
            isDay: 1,
          ),
        ),
      );
      final secondCurrentController = CurrentConditionsController(
        api: FakeCurrentConditionsApi(
          CurrentConditions(
            time: DateTime(2026, 2, 10, 12, 30),
            temperature: 9,
            weatherCode: 3,
            windSpeed: 4.2,
            windDirection: 180,
            humidity: 60,
            isDay: 1,
          ),
        ),
      );

      await _pumpSection(
        tester,
        controller: hourlyController,
        currentConditionsController: firstCurrentController,
        city: city,
      );
      await tester.runAsync(() async {
        await hourlyController.loadForCity(city);
      });
      await tester.pumpAndSettle();

      expect(find.text('Now'), findsNothing);

      await _pumpSection(
        tester,
        controller: hourlyController,
        currentConditionsController: secondCurrentController,
        city: city,
      );
      await tester.runAsync(() async {
        await secondCurrentController.loadForCity(city);
      });
      await tester.pumpAndSettle();

      expect(find.text('Now'), findsOneWidget);
      expect(find.byKey(const Key('hourly-forecast-now-badge-0')), findsOneWidget);
    },
  );
}
