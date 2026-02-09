import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import 'package:frontend/models/city_suggestion.dart';
import 'package:frontend/services/api_client.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await dotenv.load(fileName: '.env');
  });

  test('returns empty list for short input', () async {
    final client = ApiClient(dio: Dio());

    final results = await client.searchCity('L');

    expect(results, isEmpty);
  });

  test('parses response into list correctly', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final baseUrl = dotenv.env['API_BASE_URL']!;

    adapter.onGet(
      '$baseUrl/api/geocoding',
      (server) => server.reply(
        200,
        {
          'results': [
            {
              'id': 1,
              'name': 'London',
              'country': 'UK',
              'admin1': 'England',
              'latitude': 51.5,
              'longitude': -0.1,
            }
          ]
        },
      ),
      queryParameters: {'q': 'Lon'},
    );

    final client = ApiClient(dio: dio);
    final results = await client.searchCity('Lon');

    expect(results, hasLength(1));
    expect(results.first, isA<CitySuggestion>());
    expect(results.first.name, 'London');
  });

  test('throws ApiResponseException on non-200 response', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final baseUrl = dotenv.env['API_BASE_URL']!;

    adapter.onGet(
      '$baseUrl/api/geocoding',
      (server) => server.reply(500, {'error': 'fail'}),
      queryParameters: {'q': 'Lon'},
    );

    final client = ApiClient(dio: dio);

    expect(
      () => client.searchCity('Lon'),
      throwsA(isA<ApiResponseException>()),
    );
  });

  test('throws ApiParsingException on invalid results shape', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final baseUrl = dotenv.env['API_BASE_URL']!;

    adapter.onGet(
      '$baseUrl/api/geocoding',
      (server) => server.reply(200, {'results': {}}),
      queryParameters: {'q': 'Lon'},
    );

    final client = ApiClient(dio: dio);

    expect(
      () => client.searchCity('Lon'),
      throwsA(isA<ApiParsingException>()),
    );
  });
}
