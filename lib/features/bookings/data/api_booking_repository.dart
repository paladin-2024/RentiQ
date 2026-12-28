import '../../../core/api.dart';
import '../../../core/dates.dart';
import '../../cars/domain/car.dart';
import '../domain/booking.dart';

class ApiBookingRepository implements BookingRepository {
  ApiBookingRepository(this._api);
  final Api _api;

  @override
  Future<Booking> create(int carId, Period period, PaymentMethod payment) async => _booking(
    await _api.post('/bookings', {
      'carId': carId,
      'from': isoDate(period.from),
      'to': isoDate(period.to),
      'paymentMethod': payment.name.toUpperCase(),
    }),
  );

  @override
  Future<List<Booking>> mine() async => _bookings(await _api.get('/bookings'));

  @override
  Future<void> cancel(int id) => _api.post('/bookings/$id/cancel');

  @override
  Future<List<Booking>> forCompany() async => _bookings(await _api.get('/company/bookings'));

  @override
  Future<void> answer(int id, {required bool accept}) =>
      _api.post('/company/bookings/$id/${accept ? 'confirm' : 'decline'}');

  static List<Booking> _bookings(dynamic json) => [for (final b in json as List) _booking(b)];

  static Booking _booking(dynamic j) => Booking(
    id: j['id'],
    carId: j['carId'],
    carName: '${j['make']} ${j['model']}',
    category: CarCategory.values.byName((j['category'] as String).toLowerCase()),
    plate: j['plate'],
    companyId: j['companyId'],
    contactName: j['contactName'],
    contactPhone: j['contactPhone'],
    period: Period(parseDate(j['from']), parseDate(j['to'])),
    status: BookingStatus.values.byName((j['status'] as String).toLowerCase()),
    payment: PaymentMethod.values.byName((j['paymentMethod'] as String).toLowerCase()),
    totalUsd: j['totalUsd'],
    totalCdf: j['totalCdf'],
  );
}
