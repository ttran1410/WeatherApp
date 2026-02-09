import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';

abstract class CitySearchApi {
  Future<List<CitySuggestion>> searchCity(String query);
}

abstract class CurrentConditionsApi {
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  });
}

class ApiClient implements CitySearchApi, CurrentConditionsApi {
  ApiClient({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return [];
    }

    final baseUrl = dotenv.env['API_BASE_URL'];
    if (baseUrl == null || baseUrl.isEmpty) {
      throw Exception('API_BASE_URL is not set');
    }

    final response = await _dio.get(
      '$baseUrl/api/geocoding',
      queryParameters: {'q': trimmed},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch suggestions');
    }

    final data = response.data as Map<String, dynamic>;
    final results = (data['results'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(CitySuggestion.fromJson)
        .toList();
    return results;
  }

  @override
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    final baseUrl = dotenv.env['API_BASE_URL'];
    if (baseUrl == null || baseUrl.isEmpty) {
      throw Exception('API_BASE_URL is not set');
    }

    final response = await _dio.get(
      '$baseUrl/api/forecast',
      queryParameters: {
        'lat': lat,
        'lon': lon,
        'timezone': timezone,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch current conditions');
    }

    final data = response.data as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>?;
    if (current == null) {
      throw Exception('Current conditions missing');
    }
    return CurrentConditions.fromJson(current);
  }
}
