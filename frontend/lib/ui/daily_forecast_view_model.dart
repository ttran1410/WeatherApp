import 'package:flutter/foundation.dart';

class DailyForecastViewModel extends ChangeNotifier {
  int _selectedDayIndex = 0;
  int? _hoveredDayIndex;

  int get selectedDayIndex => _selectedDayIndex;
  int? get hoveredDayIndex => _hoveredDayIndex;

  void selectDay(int index) {
    if (_selectedDayIndex == index) {
      return;
    }
    _selectedDayIndex = index;
    notifyListeners();
  }

  void setHoveredDay(int? index) {
    if (_hoveredDayIndex == index) {
      return;
    }
    _hoveredDayIndex = index;
    notifyListeners();
  }

  int safeSelectedIndex(int daysLength) {
    if (daysLength <= 0) return 0;
    final int max = daysLength - 1;
    if (_selectedDayIndex < 0) return 0;
    if (_selectedDayIndex > max) return max;
    return _selectedDayIndex;
  }

}
