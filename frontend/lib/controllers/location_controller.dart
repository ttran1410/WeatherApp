import 'package:flutter/foundation.dart';

import '../models/city_suggestion.dart';

class LocationController extends ChangeNotifier {
  CitySuggestion? _selectedCity;

  CitySuggestion? get selectedCity => _selectedCity;

  void setSelectedCity(CitySuggestion city) {
    _selectedCity = city;
    notifyListeners();
  }

  void clearSelection() {
    if (_selectedCity == null) {
      return;
    }
    _selectedCity = null;
    notifyListeners();
  }
}
