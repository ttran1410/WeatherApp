import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import 'package:frontend/models/current_conditions.dart';
import 'package:frontend/services/api_client.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await dotenv.load(
      fileName: '.env',
      mergeWith: {'API_BASE_URL': 'https://example.test'},
    );
  });

  test('fetchCurrentConditions parses current block', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(200, {
        'latitude': 51.5,
        'longitude': -0.1,
        'timezone': 'Europe/London',
        'current': {
          'time': '2026-02-09T12:00',
          'temperature': 10.5,
          'weather_code': 3,
          'wind_speed': 4.2,
          'wind_direction': 180,
          'humidity': 60,
          'is_day': 1,
        },
      }),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
      },
    );

    final CurrentConditions result =
        await api.fetchCurrentConditions(lat: 51.5, lon: -0.1);

    expect(result.temperature, 10.5);
    expect(result.weatherCode, 3);
    expect(result.windSpeed, 4.2);
    expect(result.humidity, 60);
  });

  test('fetchCurrentConditions throws ApiResponseException on non-200', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(500, {'error': 'fail'}),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
      },
    );

    expect(
      () => api.fetchCurrentConditions(lat: 51.5, lon: -0.1),
      throwsA(isA<ApiResponseException>()),
    );
  });

  test('fetchCurrentConditions throws ApiParsingException on invalid current block', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(200, {
        'latitude': 51.5,
        'longitude': -0.1,
        'timezone': 'Europe/London',
        'current': 'bad-shape',
      }),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
      },
    );

    expect(
      () => api.fetchCurrentConditions(lat: 51.5, lon: -0.1),
      throwsA(isA<ApiParsingException>()),
    );
  });

  test('fetchHourlyForecast parses hourly block', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(200, {
        'latitude': 51.5,
        'longitude': -0.1,
        'timezone': 'Europe/London',
        'current': {
          'time': '2026-02-09T12:00',
          'temperature': 10.5,
          'weather_code': 3,
          'wind_speed': 4.2,
          'wind_direction': 180,
          'humidity': 60,
          'is_day': 1,
        },
        'hourly': [
          {
            'time': '2026-02-09T12:00',
            'temperature': 10.0,
            'weather_code': 3,
            'precipitation_probability': 20,
            'wind_speed': 4.0,
            'is_day': 1,
          },
        ],
      }),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
        'hours': 24,
      },
    );

    final result = await api.fetchHourlyForecast(lat: 51.5, lon: -0.1);
    expect(result.hourly, hasLength(1));
    expect(result.hourly.first.temperature, 10.0);
    expect(result.hourly.first.precipitationProbability, 20);
  });

  test('fetchHourlyForecast throws ApiResponseException on non-200', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(500, {'error': 'fail'}),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
        'hours': 24,
      },
    );

    expect(
      () => api.fetchHourlyForecast(lat: 51.5, lon: -0.1),
      throwsA(isA<ApiResponseException>()),
    );
  });

  test('fetchHourlyForecast throws ApiParsingException on missing hourly block', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(200, {
        'latitude': 51.5,
        'longitude': -0.1,
        'timezone': 'Europe/London',
        'current': {
          'time': '2026-02-09T12:00',
          'temperature': 10.5,
          'weather_code': 3,
          'wind_speed': 4.2,
          'wind_direction': 180,
          'humidity': 60,
          'is_day': 1,
        },
      }),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
        'hours': 24,
      },
    );

    expect(
      () => api.fetchHourlyForecast(lat: 51.5, lon: -0.1),
      throwsA(isA<ApiParsingException>()),
    );
  });

  test('fetchHourlyForecast throws ApiParsingException on invalid hourly shape', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    final api = ApiClient(dio: dio);

    adapter.onGet(
      'https://example.test/api/forecast',
      (server) => server.reply(200, {
        'hourly': 'bad-shape',
      }),
      queryParameters: {
        'lat': 51.5,
        'lon': -0.1,
        'timezone': 'auto',
        'hours': 24,
      },
    );

    expect(
      () => api.fetchHourlyForecast(lat: 51.5, lon: -0.1),
      throwsA(isA<ApiParsingException>()),
    );
  });
}
