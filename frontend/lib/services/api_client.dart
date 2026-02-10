import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';
import '../models/daily_forecast.dart';
import '../models/hourly_forecast.dart';

/// Custom exception for missing API base URL
class MissingApiBaseUrlException implements Exception {
  final String message;
  MissingApiBaseUrlException([this.message = 'API_BASE_URL is not set']);
  @override
  String toString() => 'MissingApiBaseUrlException: $message';
}

/// Custom exception for failed API responses
class ApiResponseException implements Exception {
  final String message;
  final int? statusCode;
  ApiResponseException(this.message, [this.statusCode]);
  @override
  String toString() => 'ApiResponseException: $message (status: $statusCode)';
}

/// Custom exception for parsing errors
class ApiParsingException implements Exception {
  final String message;
  ApiParsingException(this.message);
  @override
  String toString() => 'ApiParsingException: $message';
}
abstract class DailyForecastApi {
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  });
}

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

abstract class HourlyForecastApi {
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  });
}

class ApiClient implements CitySearchApi, CurrentConditionsApi, DailyForecastApi, HourlyForecastApi {
  ApiClient({Dio? dio}) : _dio = dio ?? Dio();
  @override
  Future<DailyForecastResponse> fetchDailyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    final baseUrl = dotenv.env['API_BASE_URL'];
    if (baseUrl == null || baseUrl.isEmpty) {
      throw MissingApiBaseUrlException();
    }
    try {
      final response = await _dio.get(
        '$baseUrl/api/daily-forecast',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'timezone': timezone,
        },
      );
      if (response.statusCode != 200) {
        throw ApiResponseException(
          'Failed to fetch daily forecast',
          response.statusCode,
        );
      }
      final data = response.data;
      if (data == null) {
        throw ApiParsingException('Daily forecast response is null');
      }
      if (data is! Map<String, dynamic>) {
        throw ApiParsingException('Unexpected response format for daily forecast: ${data.runtimeType}');
      }
      try {
        return DailyForecastResponse.fromJson(data);
      } catch (e) {
        throw ApiParsingException('Failed to parse DailyForecastResponse: $e');
      }
    } on DioError catch (e) {
      throw ApiResponseException('Network error: ${e.message}', e.response?.statusCode);
    } on ApiResponseException {
      rethrow;
    } on ApiParsingException {
      rethrow;
    } catch (e) {
      throw ApiParsingException('Error parsing daily forecast: $e');
    }
  }

  final Dio _dio;

  @override
  Future<List<CitySuggestion>> searchCity(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return [];
    }
    final baseUrl = dotenv.env['API_BASE_URL'];
    if (baseUrl == null || baseUrl.isEmpty) {
      throw MissingApiBaseUrlException();
    }
    try {
      final response = await _dio.get(
        '$baseUrl/api/geocoding',
        queryParameters: {'q': trimmed},
      );
      if (response.statusCode != 200) {
        throw ApiResponseException('Failed to fetch suggestions', response.statusCode);
      }
      final data = response.data;
      if (data == null) {
        throw ApiParsingException('City suggestions response is null');
      }
      if (data is! Map<String, dynamic>) {
        throw ApiParsingException('Unexpected response format for city suggestions: ${data.runtimeType}');
      }
      final resultsRaw = data['results'];
      if (resultsRaw == null) {
        return [];
      }
      if (resultsRaw is! List) {
        throw ApiParsingException('City suggestions results field is not a List: ${resultsRaw.runtimeType}');
      }
      try {
        final results = resultsRaw
            .cast<Map<String, dynamic>>()
            .map(CitySuggestion.fromJson)
            .toList();
        return results;
      } catch (e) {
        throw ApiParsingException('Failed to parse CitySuggestion list: $e');
      }
    } on DioError catch (e) {
      throw ApiResponseException('Network error: ${e.message}', e.response?.statusCode);
    } on ApiResponseException {
      rethrow;
    } on ApiParsingException {
      rethrow;
    } catch (e) {
      throw ApiParsingException('Error parsing city suggestions: $e');
    }
  }

  @override
  Future<CurrentConditions> fetchCurrentConditions({
    required double lat,
    required double lon,
    String timezone = 'auto',
  }) async {
    final baseUrl = dotenv.env['API_BASE_URL'];
    if (baseUrl == null || baseUrl.isEmpty) {
      throw MissingApiBaseUrlException();
    }
    try {
      final response = await _dio.get(
        '$baseUrl/api/forecast',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'timezone': timezone,
        },
      );
      if (response.statusCode != 200) {
        throw ApiResponseException('Failed to fetch current conditions', response.statusCode);
      }
      final data = response.data;
      if (data == null) {
        throw ApiParsingException('Current conditions response is null');
      }
      if (data is! Map<String, dynamic>) {
        throw ApiParsingException('Unexpected response format for current conditions: ${data.runtimeType}');
      }
      final currentRaw = data['current'];
      if (currentRaw == null) {
        throw ApiParsingException('Current conditions missing in response');
      }
      if (currentRaw is! Map<String, dynamic>) {
        throw ApiParsingException('Current conditions field is not a Map: ${currentRaw.runtimeType}');
      }
      try {
        return CurrentConditions.fromJson(currentRaw);
      } catch (e) {
        throw ApiParsingException('Failed to parse CurrentConditions: $e');
      }
    } on DioError catch (e) {
      throw ApiResponseException('Network error: ${e.message}', e.response?.statusCode);
    } on ApiResponseException {
      rethrow;
    } on ApiParsingException {
      rethrow;
    } catch (e) {
      throw ApiParsingException('Error parsing current conditions: $e');
    }
  }

  @override
  Future<HourlyForecastResponse> fetchHourlyForecast({
    required double lat,
    required double lon,
    String timezone = 'auto',
    int hours = 24,
  }) async {
    final baseUrl = dotenv.env['API_BASE_URL'];
    if (baseUrl == null || baseUrl.isEmpty) {
      throw MissingApiBaseUrlException();
    }
    try {
      final response = await _dio.get(
        '$baseUrl/api/forecast',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'timezone': timezone,
          'hours': hours,
        },
      );
      if (response.statusCode != 200) {
        throw ApiResponseException('Failed to fetch hourly forecast', response.statusCode);
      }
      final data = response.data;
      if (data == null) {
        throw ApiParsingException('Hourly forecast response is null');
      }
      if (data is! Map<String, dynamic>) {
        throw ApiParsingException('Unexpected response format for hourly forecast: ${data.runtimeType}');
      }
      if (data['hourly'] == null) {
        throw ApiParsingException('Hourly forecast missing in response');
      }
      try {
        return HourlyForecastResponse.fromJson(data);
      } catch (e) {
        throw ApiParsingException('Failed to parse HourlyForecastResponse: $e');
      }
    } on DioError catch (e) {
      throw ApiResponseException('Network error: ${e.message}', e.response?.statusCode);
    } on ApiResponseException {
      rethrow;
    } on ApiParsingException {
      rethrow;
    } catch (e) {
      throw ApiParsingException('Error parsing hourly forecast: $e');
    }
  }
}
