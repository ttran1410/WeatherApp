import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/controllers/location_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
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
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty-state')), findsOneWidget);
  });

  testWidgets('shows error state on failure', (tester) async {
    final api = FakeApiError();

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('error-state')), findsOneWidget);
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
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.text('London'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('selected-city')), findsOneWidget);
    expect(find.textContaining('London'), findsWidgets);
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
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.text('London'));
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
          locationController: locationController,
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('city-search-input')), 'Lo');
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete([]);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('debounce cancels and ignores <2 chars', (tester) async {
    final api = FakeApiRecorder();

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: api,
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
}
