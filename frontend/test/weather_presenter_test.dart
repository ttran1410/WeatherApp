import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/ui/weather_presenter.dart';

void main() {
  group('WeatherPresenter.displayDailyDate', () {
    test('returns Today prefix when forecast date matches local day', () {
      final result = WeatherPresenter.displayDailyDate(
        '2026-02-13',
        now: DateTime(2026, 2, 13, 9, 30),
      );

      expect(result, 'Today, Fri, Feb 13');
    });

    test('returns weekday-first date when forecast date is not today', () {
      final result = WeatherPresenter.displayDailyDate(
        '2026-02-14',
        now: DateTime(2026, 2, 13, 9, 30),
      );

      expect(result, 'Sat, Feb 14');
    });

    test('returns original value when date cannot be parsed', () {
      final result = WeatherPresenter.displayDailyDate(
        'not-a-date',
        now: DateTime(2026, 2, 13),
      );

      expect(result, 'not-a-date');
    });
  });
}
