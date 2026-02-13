import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controllers/daily_forecast_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/models/daily_forecast.dart';
import 'package:frontend/services/api_client.dart';
import 'package:frontend/ui/daily_forecast_section.dart';
import 'package:frontend/ui/weather_presenter.dart';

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

class FakeDelayedDailyForecastApi implements DailyForecastApi {
  FakeDelayedDailyForecastApi(this.completer);

  final Completer<DailyForecastResponse> completer;

  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) {
    return completer.future;
  }
}

class FakeTodayDailyForecastApi implements DailyForecastApi {
  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return DailyForecastResponse(
      daily: [
        DailyForecastDay(
          date: _todayIsoDate(),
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

class FakeTwoDayDailyForecastApi implements DailyForecastApi {
  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return DailyForecastResponse(
      daily: const [
        DailyForecastDay(
          date: '2026-02-09',
          temperatureMin: 10.0,
          temperatureMax: 15.0,
          weatherCode: 1,
          humidity: 80.0,
          windSpeed: 5.0,
        ),
        DailyForecastDay(
          date: '2026-02-10',
          temperatureMin: 7.0,
          temperatureMax: 12.0,
          weatherCode: 3,
          humidity: 55.0,
          windSpeed: 3.2,
        ),
      ],
    );
  }
}

class FakeFailingDailyForecastApi implements DailyForecastApi {
  int callCount = 0;

  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    callCount++;
    throw Exception('fail');
  }
}

class FakeStaticDailyForecastApi implements DailyForecastApi {
  FakeStaticDailyForecastApi(this.response);

  final DailyForecastResponse response;

  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return response;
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

String _formatIsoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String _todayIsoDate() => _formatIsoDate(DateTime.now());

Future<void> _pumpSection(
  WidgetTester tester, {
  required DailyForecastController controller,
  required CitySuggestion city,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: DailyForecastSection(controller: controller, selectedCity: city),
      ),
    ),
  );
}

void main() {
  testWidgets('Daily forecast controller loads and exposes forecast', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = _city();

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

  testWidgets('shows loading skeleton while daily forecast is loading', (
    WidgetTester tester,
  ) async {
    final completer = Completer<DailyForecastResponse>();
    final controller = DailyForecastController(
      api: FakeDelayedDailyForecastApi(completer),
    );
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    controller.loadForCity(city);
    await tester.pump();

    expect(find.byKey(const Key('daily-forecast-loading')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    completer.complete(
      DailyForecastResponse(
        daily: [
          const DailyForecastDay(
            date: '2026-02-09',
            temperatureMin: 10,
            temperatureMax: 15,
            weatherCode: 1,
            humidity: 80,
            windSpeed: 5,
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  });

  testWidgets('shows error with retry button on failure', (
    WidgetTester tester,
  ) async {
    final api = FakeFailingDailyForecastApi();
    final controller = DailyForecastController(api: api);
    final city = _city();

    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-forecast-error')), findsOneWidget);
    expect(find.byKey(const Key('daily-forecast-retry')), findsOneWidget);

    await tester.tap(find.byKey(const Key('daily-forecast-retry')));
    await tester.pumpAndSettle();
    expect(api.callCount, 2);
  });

  testWidgets('shows forecast cards and updated timestamp on success', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = _city();
    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-forecast-data')), findsOneWidget);
    expect(find.byKey(const Key('daily-forecast-header')), findsOneWidget);
    expect(find.byKey(const Key('daily-forecast-header-icon')), findsOneWidget);
    expect(find.byKey(const Key('daily-forecast-updated')), findsOneWidget);
    expect(find.textContaining('H 15°'), findsOneWidget);
    expect(find.textContaining('L 10°'), findsOneWidget);
  });

  testWidgets('tapping a card opens details sheet with humidity and wind', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = _city();
    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('daily-forecast-card-0')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('daily-forecast-details-weather-icon')),
      findsOneWidget,
    );
    expect(find.text('Humidity: 80%'), findsOneWidget);
    expect(find.text('Wind: 5 m/s'), findsOneWidget);
  });

  testWidgets('uses list on narrow screens and grid on wide screens', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = _city();

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.binding.setSurfaceSize(const Size(500, 900));
    await _pumpSection(tester, controller: controller, city: city);
    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('daily-forecast-list')), findsOneWidget);
    expect(find.byKey(const Key('daily-forecast-grid')), findsNothing);

    await tester.binding.setSurfaceSize(const Size(900, 900));
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpSection(tester, controller: controller, city: city);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('daily-forecast-grid')), findsOneWidget);
    expect(find.byKey(const Key('daily-forecast-list')), findsNothing);
  });

  testWidgets(
    'uses desktop details panel instead of bottom sheet on wide web layout',
    (WidgetTester tester) async {
      final controller = DailyForecastController(api: FakeDailyForecastApi());
      final city = _city();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: 1280,
                maxWidth: 1280,
                child: SizedBox(
                  width: 1280,
                  child: DailyForecastSection(
                    controller: controller,
                    selectedCity: city,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.loadForCity(city);
      });
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('daily-forecast-grid-desktop')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily-forecast-detail-panel')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily-forecast-header-icon')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily-forecast-details-weather-icon')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('daily-forecast-card-0')));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(
        find.byKey(const Key('daily-forecast-detail-panel')),
        findsOneWidget,
      );
    },
  );

  testWidgets('card semantics include date and high low values', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = _city();
    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(
        'Mon, Feb 9. Cloudy. Low 10 degrees. High 15 degrees.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows Today label for first day in card and details', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(
      api: FakeTodayDailyForecastApi(),
    );
    final city = _city();
    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    final dateText = WeatherPresenter.displayDate(_todayIsoDate());
    final todayLabel = 'Today, $dateText';
    expect(
      find.byKey(const Key('daily-forecast-today-badge-0')),
      findsOneWidget,
    );
    expect(find.text('Today'), findsOneWidget);
    expect(find.text(dateText), findsOneWidget);

    await tester.tap(find.byKey(const Key('daily-forecast-card-0')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(todayLabel),
      ),
      findsOneWidget,
    );
  });

  testWidgets('mobile tap opens bottom sheet with visible details', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(api: FakeDailyForecastApi());
    final city = _city();

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.binding.setSurfaceSize(const Size(390, 844));
    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('daily-forecast-card-0')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Humidity: 80%'), findsOneWidget);
    expect(find.text('Wind: 5 m/s'), findsOneWidget);
  });

  testWidgets('mobile tapping different cards shows matching day details', (
    WidgetTester tester,
  ) async {
    final controller = DailyForecastController(
      api: FakeTwoDayDailyForecastApi(),
    );
    final city = _city();

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.binding.setSurfaceSize(const Size(390, 844));
    await _pumpSection(tester, controller: controller, city: city);

    await tester.runAsync(() async {
      await controller.loadForCity(city);
    });
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('daily-forecast-card-0')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Humidity: 80%'), findsOneWidget);
    expect(find.text('Wind: 5 m/s'), findsOneWidget);

    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('daily-forecast-card-1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Humidity: 55%'), findsOneWidget);
    expect(find.text('Wind: 3 m/s'), findsOneWidget);
  });

  testWidgets('replacing daily controller instance keeps section reactive', (
    tester,
  ) async {
    final city = _city();
    final firstController = DailyForecastController(
      api: FakeStaticDailyForecastApi(
        const DailyForecastResponse(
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
        ),
      ),
    );
    final secondController = DailyForecastController(
      api: FakeStaticDailyForecastApi(
        const DailyForecastResponse(
          daily: [
            DailyForecastDay(
              date: '2026-02-10',
              temperatureMin: 13.0,
              temperatureMax: 24.0,
              weatherCode: 3,
              humidity: 60.0,
              windSpeed: 4.0,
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
    expect(find.textContaining('H 15°'), findsOneWidget);

    await _pumpSection(tester, controller: secondController, city: city);
    await tester.runAsync(() async {
      await secondController.loadForCity(city);
    });
    await tester.pumpAndSettle();

    expect(find.textContaining('H 24°'), findsOneWidget);
    expect(find.textContaining('H 15°'), findsNothing);
  });
}
