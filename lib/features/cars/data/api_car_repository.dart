import '../../../core/api.dart';
import '../../../core/dates.dart';
import '../../auth/domain/auth.dart';
import '../domain/car.dart';

class ApiCarRepository implements CarRepository {
  ApiCarRepository(this._api);
  final Api _api;

  @override
  Future<List<Car>> search(City city, Period? period) async => _cars(
    await _api.get(
      '/cars',
      public: true,
      query: {
        'city': city.name.toUpperCase(),
        if (period != null) ...{'from': isoDate(period.from), 'to': isoDate(period.to)},
      },
    ),
  );

  @override
  Future<Car> get(int id) async => _car(await _api.get('/cars/$id', public: true));

  @override
  Future<List<Car>> fleet() async => _cars(await _api.get('/company/cars'));

  @override
  Future<void> save(CarDetails d, {int? id}) async {
    final body = {
      'make': d.make,
      'model': d.model,
      'year': d.year,
      'category': d.category.name.toUpperCase(),
      'seats': d.seats,
      'automatic': d.automatic,
      'fourByFour': d.fourByFour,
      'plate': d.plate,
      'usdPerDay': d.usdPerDay,
      'listed': d.listed,
    };
    id == null ? await _api.post('/company/cars', body) : await _api.put('/company/cars/$id', body);
  }

  static List<Car> _cars(dynamic json) => [for (final c in json as List) _car(c)];

  static Car _car(dynamic j) => Car(
    id: j['id'],
    companyId: j['companyId'],
    companyName: j['companyName'],
    make: j['make'],
    model: j['model'],
    year: j['year'],
    category: CarCategory.values.byName((j['category'] as String).toLowerCase()),
    seats: j['seats'],
    automatic: j['automatic'],
    fourByFour: j['fourByFour'],
    plate: j['plate'],
    listed: j['listed'],
    usdPerDay: j['usdPerDay'],
    cdfPerDay: j['cdfPerDay'],
    available: j['available'],
    booked: [for (final p in j['booked'] as List) Period(parseDate(p['from']), parseDate(p['to']))],
  );
}
