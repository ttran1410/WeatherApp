// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/controllers/location_controller.dart';
import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/models/current_conditions.dart';
import 'package:frontend/screens/search_screen.dart';
import 'package:frontend/services/api_client.dart';

class FakeApi implements CitySearchApi {
  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    return [];
  }
}

class FakeCurrentConditionsApi implements CurrentConditionsApi {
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

void main() {
  testWidgets('Search screen renders input', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: FakeApi(),
          currentConditionsApi: FakeCurrentConditionsApi(),
          locationController: LocationController(),
        ),
      ),
    );

    expect(find.byKey(const Key('city-search-input')), findsOneWidget);
  });
}
