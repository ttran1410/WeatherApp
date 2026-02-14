import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/controllers/location_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/models/current_conditions.dart';
import 'package:frontend/models/daily_forecast.dart';
import 'package:frontend/models/hourly_forecast.dart';
import 'package:frontend/screens/search_screen.dart';
import 'package:frontend/services/api_client.dart';

class FakeApiSuccess implements CitySearchApi {
  FakeApiSuccess(this.results);
  final List<CitySuggestion> results;

  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    return results;
  }
}

class FakeApiError implements CitySearchApi {
  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    throw Exception('fail');
  }
}

class FakeApiDelayed implements CitySearchApi {
  FakeApiDelayed(this.completer);
  final Completer<List<CitySuggestion>> completer;

  @override
  Future<List<CitySuggestion>> searchCity(String query) {
    return completer.future;
  }
}

class FakeApiRecorder implements CitySearchApi {
  final List<String> calls = [];

  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    calls.add(query);
    return [];
  }
}

class FakeCurrentConditionsSuccess implements CurrentConditionsApi {
  @override
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return CurrentConditions(
      time: DateTime(2026, 2, 9, 12),
      temperature: 10.5,
      weatherCode: 3,
      windSpeed: 4.2,
      windDirection: 180,
      humidity: 60,
      isDay: 1,
    );
  }
}

class FakeCurrentConditionsError implements CurrentConditionsApi {
  @override
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    throw Exception('fail');
  }
}

class FakeCurrentConditionsDelayed implements CurrentConditionsApi {
  FakeCurrentConditionsDelayed(this.completer);

  final Completer<CurrentConditions> completer;

  @override
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) {
    return completer.future;
  }
}

class FakeDailyForecastSuccess implements DailyForecastApi {
  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    return DailyForecastResponse(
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
    );
  }
}

class FakeHourlyForecastRecorder implements HourlyForecastApi {
  final List<(double lat, double lon, String timezone, int hours)> calls = [];

  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) async {
    calls.add((lat, lon, timezone, hours));
    return const HourlyForecastResponse(hourly: []);
  }
}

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

void main() {
  late LocationController locationController;

  setUp(() {
    locationController = LocationController();
  });

  tearDown(() {
    locationController.dispose();
  });

  testWidgets('shows empty state when no results', (tester) async {
    final api = FakeApiSuccess([]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty-state')), findsOneWidget);
    expect(
      find.text('No results. Try another city or spelling.'),
      findsOneWidget,
    );
  });

  testWidgets('shows error state on failure', (tester) async {
    final api = FakeApiError();

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('error-state')), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('selecting a suggestion updates selection text', (tester) async {
    final api = FakeApiSuccess([
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('London, England, UK'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('selected-city')), findsOneWidget);
    expect(find.textContaining('London'), findsWidgets);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.bySemanticsLabel('London, England, UK'), findsOneWidget);
  });

  testWidgets('clears selection on query change', (tester) async {
    final api = FakeApiSuccess([]);

    locationController.setSelectedCity(
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    expect(find.byKey(const Key('selected-city')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump();

    expect(locationController.selectedCity, isNull);
    expect(find.byKey(const Key('selected-city')), findsNothing);
  });

  testWidgets('does not show empty state when selected', (tester) async {
    final api = FakeApiSuccess([
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('London, England, UK'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('selected-city')), findsOneWidget);
    expect(find.byKey(const Key('empty-state')), findsNothing);
  });

  testWidgets('shows loading indicator while waiting', (tester) async {
    final completer = Completer<List<CitySuggestion>>();
    final api = FakeApiDelayed(completer);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.cloud), findsOneWidget);
    expect(find.text('Fetching suggestions…'), findsOneWidget);

    completer.complete([]);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows current location row when provided', (tester) async {
    final api = FakeApiSuccess([
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
          onUseCurrentLocation: () {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('use-current-location')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('use-current-location')), findsNothing);
  });

  testWidgets('hides current location row when not provided', (tester) async {
    final api = FakeApiSuccess([
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('use-current-location')), findsNothing);
  });

  testWidgets('debounce cancels and ignores <2 chars', (tester) async {
    final api = FakeApiRecorder();

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'L');
    await tester.pump(const Duration(milliseconds: 400));

    expect(api.calls, isEmpty);

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 150));

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lon');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(api.calls, ['Lon']);
  });

  testWidgets(
    'ignores stale results when query is cleared during an in-flight request',
    (tester) async {
      final completer = Completer<List<CitySuggestion>>();
      final api = FakeApiDelayed(completer);

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(
            api: api,
            currentConditionsApi: FakeCurrentConditionsSuccess(),
            locationController: locationController,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lon');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      completer.complete([
        const CitySuggestion(
          id: 1,
          name: 'London',
          country: 'UK',
          admin1: 'England',
          latitude: 51.5,
          longitude: -0.1,
        ),
      ]);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('suggestion-list')), findsNothing);
      expect(find.bySemanticsLabel('London, England, UK'), findsNothing);
    },
  );

  testWidgets(
    'ignores stale results when query becomes shorter than two characters',
    (tester) async {
      final completer = Completer<List<CitySuggestion>>();
      final api = FakeApiDelayed(completer);

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(
            api: api,
            currentConditionsApi: FakeCurrentConditionsSuccess(),
            locationController: locationController,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lon');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      await tester.enterText(find.byKey(const Key('city-search-input')), 'L');
      await tester.pumpAndSettle();

      completer.complete([
        const CitySuggestion(
          id: 1,
          name: 'London',
          country: 'UK',
          admin1: 'England',
          latitude: 51.5,
          longitude: -0.1,
        ),
      ]);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('suggestion-list')), findsNothing);
      expect(find.bySemanticsLabel('London, England, UK'), findsNothing);
    },
  );

  testWidgets('shows current conditions loading state', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      final completer = Completer<CurrentConditions>();
      final api = FakeApiSuccess([
        const CitySuggestion(
          id: 1,
          name: 'London',
          country: 'UK',
          admin1: 'England',
          latitude: 51.5,
          longitude: -0.1,
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(
            api: api,
            currentConditionsApi: FakeCurrentConditionsDelayed(completer),
            locationController: locationController,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('London, England, UK'));
      await tester.pump();

      expect(
        find.byKey(const Key('current-conditions-loading')),
        findsOneWidget,
      );

      completer.complete(
        CurrentConditions(
          time: DateTime(2026, 2, 9, 12),
          temperature: 10.5,
          weatherCode: 3,
          windSpeed: 4.2,
          windDirection: 180,
          humidity: 60,
          isDay: 1,
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('current-conditions-data')), findsOneWidget);
      expect(
        find.byKey(const Key('current-conditions-weather-icon')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('current-conditions-metric-wind-speed-icon')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('current-conditions-metric-wind-direction-icon')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('current-conditions-metric-humidity-icon')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('current-conditions-metric-day-night-icon')),
        findsOneWidget,
      );
      expect(find.text('11°'), findsOneWidget);
      expect(find.text('10.5°'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Temperature 11 degrees',
        ),
        findsOneWidget,
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('shows current conditions error state', (tester) async {
    final api = FakeApiSuccess([
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsError(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('London, England, UK'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('current-conditions-error')), findsOneWidget);
    expect(find.text('Unable to load current conditions'), findsOneWidget);
  });

  testWidgets('shows last updated timestamp on success', (tester) async {
    final api = FakeApiSuccess([
      const CitySuggestion(
        id: 1,
        name: 'London',
        country: 'UK',
        admin1: 'England',
        latitude: 51.5,
        longitude: -0.1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          currentConditionsApi: FakeCurrentConditionsSuccess(),
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('London, England, UK'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('current-conditions-updated')), findsOneWidget);
  });

  testWidgets(
    'renders hourly section between current conditions and daily forecast',
    (tester) async {
      final api = FakeApiSuccess([
        const CitySuggestion(
          id: 1,
          name: 'London',
          country: 'UK',
          admin1: 'England',
          latitude: 51.5,
          longitude: -0.1,
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(
            api: api,
            currentConditionsApi: FakeCurrentConditionsSuccess(),
            hourlyForecastApi: FakeHourlyForecastSuccess(),
            dailyForecastApi: FakeDailyForecastSuccess(),
            locationController: locationController,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('London, England, UK'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('hourly-forecast-header')), findsOneWidget);
      expect(find.byKey(const Key('hourly-forecast-prev')), findsNothing);
      expect(find.byKey(const Key('hourly-forecast-next')), findsNothing);
      expect(
        find.byKey(const Key('hourly-forecast-now-badge-0')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('hourly-forecast-card-0')),
          matching: find.text('11°'),
        ),
        findsOneWidget,
      );
      expect(find.text('10°'), findsNothing);
      expect(find.byKey(const Key('daily-forecast-header')), findsOneWidget);

      final allElements = tester.allElements.toList();
      final currentCardIndex = allElements.indexOf(
        find.byKey(const Key('current-conditions-card')).evaluate().single,
      );
      final hourlyHeaderIndex = allElements.indexOf(
        find.byKey(const Key('hourly-forecast-header')).evaluate().single,
      );
      final dailyHeaderIndex = allElements.indexOf(
        find.byKey(const Key('daily-forecast-header')).evaluate().single,
      );
      expect(hourlyHeaderIndex, greaterThan(currentCardIndex));
      expect(dailyHeaderIndex, greaterThan(hourlyHeaderIndex));
    },
  );

  testWidgets(
    'selecting a suggestion triggers hourly forecast load when API is provided',
    (tester) async {
      final api = FakeApiSuccess([
        const CitySuggestion(
          id: 1,
          name: 'London',
          country: 'UK',
          admin1: 'England',
          latitude: 51.5,
          longitude: -0.1,
        ),
      ]);
      final hourlyApi = FakeHourlyForecastRecorder();

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(
            api: api,
            currentConditionsApi: FakeCurrentConditionsSuccess(),
            hourlyForecastApi: hourlyApi,
            locationController: locationController,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('London, England, UK'));
      await tester.pumpAndSettle();

      expect(hourlyApi.calls, hasLength(1));
      expect(hourlyApi.calls.first.$1, 51.5);
      expect(hourlyApi.calls.first.$2, -0.1);
      expect(hourlyApi.calls.first.$3, 'auto');
      expect(hourlyApi.calls.first.$4, 24);
    },
  );

  testWidgets(
    'query change after selection clears state without extra hourly fetch',
    (tester) async {
      final api = FakeApiSuccess([
        const CitySuggestion(
          id: 1,
          name: 'London',
          country: 'UK',
          admin1: 'England',
          latitude: 51.5,
          longitude: -0.1,
        ),
      ]);
      final hourlyApi = FakeHourlyForecastRecorder();

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(
            api: api,
            currentConditionsApi: FakeCurrentConditionsSuccess(),
            hourlyForecastApi: hourlyApi,
            locationController: locationController,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('London, England, UK'));
      await tester.pumpAndSettle();
      expect(hourlyApi.calls, hasLength(1));
      expect(find.byKey(const Key('hourly-forecast-header')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('city-search-input')), 'Lon');
      await tester.pumpAndSettle();

      expect(locationController.selectedCity, isNull);
      expect(hourlyApi.calls, hasLength(1));
      expect(find.byKey(const Key('hourly-forecast-header')), findsNothing);
    },
  );
}
