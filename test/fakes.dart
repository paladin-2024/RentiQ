import 'package:rentiq/core/api.dart';
import 'package:rentiq/core/dates.dart';
import 'package:rentiq/features/auth/domain/auth.dart';
import 'package:rentiq/features/bookings/domain/booking.dart';
import 'package:rentiq/features/cars/domain/car.dart';

const renter = User(id: 1, fullName: 'Amani Client', email: 'client@rentiq.test', phone: '+243 000');
const agent = User(
  id: 2,
  fullName: 'Agent Nyiragongo',
  email: 'goma@rentiq.test',
  phone: '+243 001',
  companyName: 'Nyiragongo Auto',
);

class FakeAuth implements AuthRepository {
  FakeAuth([this.user]);
  User? user;

  @override
  set onSessionExpired(void Function() callback) {}
  @override
  Future<User?> restore() async => user;
  @override
  Future<User> signIn(String email, String password) async =>
      password == 'rentiq-demo' ? renter : throw const ApiFailure('BAD_CREDENTIALS');
  @override
  Future<User> register(Registration registration) async => renter;
  @override
  Future<void> signOut() async {}
}

Car car(
  int id,
  int companyId,
  String company,
  String make,
  String model,
  CarCategory category,
  int seats,
  num usd, {
  bool available = true,
  bool listed = true,
  List<Period> booked = const [],
}) => Car(
  id: id,
  companyId: companyId,
  companyName: company,
  make: make,
  model: model,
  year: 2019,
  category: category,
  seats: seats,
  automatic: true,
  fourByFour: category == CarCategory.suv,
  plate: 'DEMO-00$id',
  listed: listed,
  usdPerDay: usd,
  cdfPerDay: usd * 2500,
  available: available,
  booked: booked,
);

Period inDays(int from, int to) => Period(addDays(today, from), addDays(today, to));

class FakeCars implements CarRepository {
  FakeCars(this.cars);
  final List<Car> cars;
  ApiFailure? failure;

  @override
  Future<List<Car>> search(City city, Period? period) async => failure == null ? cars : throw failure!;
  @override
  Future<Car> get(int id) async => cars.firstWhere((c) => c.id == id);
  @override
  Future<List<Car>> fleet() async => cars;
  @override
  Future<void> save(CarDetails details, {int? id}) async {}
}

Booking booking(int id, Car car, Period period, BookingStatus status, {String contact = 'Nyiragongo Auto'}) => Booking(
  id: id,
  carId: car.id,
  carName: car.name,
  category: car.category,
  plate: car.plate,
  companyId: car.companyId,
  contactName: contact,
  contactPhone: '+243 000 000 001',
  period: period,
  status: status,
  payment: PaymentMethod.mpesa,
  totalUsd: car.usdPerDay * period.days,
  totalCdf: car.cdfPerDay * period.days,
);

class FakeBookings implements BookingRepository {
  FakeBookings([this.bookings = const []]);
  final List<Booking> bookings;
  final created = <(int, Period, PaymentMethod)>[];
  final answered = <(int, bool)>[];
  ApiFailure? failure;

  @override
  Future<Booking> create(int carId, Period period, PaymentMethod payment) async {
    if (failure != null) throw failure!;
    created.add((carId, period, payment));
    return booking(9, car(carId, 1, '', '', '', CarCategory.suv, 5, 1), period, BookingStatus.pending);
  }

  @override
  Future<List<Booking>> mine() async => bookings;
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<List<Booking>> forCompany() async => bookings;
  @override
  Future<void> answer(int id, {required bool accept}) async => answered.add((id, accept));
}
