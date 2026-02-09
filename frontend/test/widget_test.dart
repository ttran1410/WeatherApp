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
import 'package:frontend/screens/search_screen.dart';
import 'package:frontend/services/api_client.dart';

class FakeApi implements CitySearchApi {
  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    return [];
  }
}

void main() {
  testWidgets('Search screen renders input', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          api: FakeApi(),
          locationController: LocationController(),
        ),
      ),
    );

    expect(find.byKey(const Key('city-search-input')), findsOneWidget);
  });
}
