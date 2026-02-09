import 'package:flutter/foundation.dart';

import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';
import '../services/api_client.dart';

class CurrentConditionsController extends ChangeNotifier {
  CurrentConditionsController({required this.api});

  final CurrentConditionsApi api;

  CurrentConditions? current;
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
      final result = await api.fetchCurrentConditions(
        lat: city.latitude,
        lon: city.longitude,
      );
      if (_isDisposed || requestId != _requestId) {
        return;
      }
      current = result;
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
      errorMessage = 'Unable to load current conditions';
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
    current = null;
    isLoading = false;
    errorMessage = null;
    lastUpdated = null;
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}