import 'package:flutter_test/flutter_test.dart';
import 'package:rentiq/core/dates.dart';
import 'package:rentiq/features/cars/presentation/weave_calendar.dart';

void main() {
  DateTime d(int day) => DateTime.utc(2027, 3, day);
  final booked = [Period(d(10), d(13))];
  const none = (from: null, to: null);

  test('first tap picks up, second returns, third starts again', () {
    final one = selectDay(none, d(3), booked);
    expect(one, (from: d(3), to: null));
    final two = selectDay(one, d(6), booked);
    expect(two, (from: d(3), to: d(6)));
    expect(selectDay(two, d(7), booked), (from: d(7), to: null));
  });

  test('a booked day cannot be a pickup day', () {
    expect(selectDay(none, d(11), booked), none);
  });

  test('the car can be returned on the day the next renter collects it', () {
    expect(selectDay((from: d(8), to: null), d(10), booked), (from: d(8), to: d(10)));
    expect(selectDay(none, d(13), booked), (from: d(13), to: null));
  });

  test('a period never crosses a booking', () {
    expect(selectDay((from: d(8), to: null), d(15), booked), (from: d(15), to: null));
    expect(selectDay((from: d(8), to: null), d(12), booked), (from: d(8), to: null));
  });

  test('tapping an earlier day moves the pickup', () {
    expect(selectDay((from: d(8), to: null), d(5), booked), (from: d(5), to: null));
  });
}
