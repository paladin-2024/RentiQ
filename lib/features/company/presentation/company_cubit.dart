import '../../../core/loadable.dart';
import '../../bookings/domain/booking.dart';
import '../../cars/domain/car.dart';

typedef CompanyData = ({List<Car> cars, List<Booking> bookings});

class CompanyCubit extends LoadCubit<CompanyData> {
  CompanyCubit(this._cars, this._bookings);
  final CarRepository _cars;
  final BookingRepository _bookings;

  @override
  Future<CompanyData> fetch() async {
    final (cars, bookings) = await (
      _cars.fleet(),
      _bookings.forCompany(),
    ).wait.onError<ParallelWaitError<dynamic, dynamic>>((e, _) => throw e.errors.$1?.error ?? e.errors.$2?.error);
    return (cars: cars, bookings: bookings);
  }

  Future<void> answer(int id, {required bool accept}) => _bookings.answer(id, accept: accept).whenComplete(load);

  Future<void> save(CarDetails details, {int? id}) async {
    await _cars.save(details, id: id);
    await load();
  }
}
