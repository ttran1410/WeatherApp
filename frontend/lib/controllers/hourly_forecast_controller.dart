import 'package:flutter/foundation.dart';

import '../models/city_suggestion.dart';
import '../models/hourly_forecast.dart';
import '../services/api_client.dart';

class HourlyForecastController extends ChangeNotifier {
  HourlyForecastController({required this.api});

  final HourlyForecastApi api;

  HourlyForecastResponse? forecast;
  bool isLoading = false;
  String? errorMessage;
  DateTime? lastUpdated;

  int _requestId = 0;
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> loadForCity(CitySuggestion city) async {
    final int requestId = ++_requestId;
    isLoading = true;
    errorMessage = null;
    if (!_isDisposed) {
      notifyListeners();
    }

    try {
      final result = await api.fetchHourlyForecast(
        lat: city.latitude,
        lon: city.longitude,
      );
      if (_isDisposed || requestId != _requestId) {
        return;
      }
      forecast = result;
      lastUpdated = DateTime.now();
      isLoading = false;
      errorMessage = null;
      if (!_isDisposed) {
        notifyListeners();
      }
    } catch (_) {
      if (_isDisposed || requestId != _requestId) {
        return;
      }
      isLoading = false;
      errorMessage = 'Unable to load hourly forecast';
      if (!_isDisposed) {
        notifyListeners();
      }
    }
  }

  void clear() {
    if (_isDisposed) {
      return;
    }
    _requestId++;
    forecast = null;
    isLoading = false;
    errorMessage = null;
    lastUpdated = null;
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
