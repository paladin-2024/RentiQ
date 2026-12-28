import '../../../core/dates.dart';
import '../../../core/loadable.dart';
import '../../auth/domain/auth.dart';
import '../domain/car.dart';

class ExploreCubit extends LoadCubit<List<Car>> {
  ExploreCubit(this._cars);
  final CarRepository _cars;

  City city = City.goma;
  Period? period;

  @override
  Future<List<Car>> fetch() => _cars.search(city, period);

  void setCity(City value) {
    city = value;
    load(keepData: false);
  }

  void setPeriod(Period? value) {
    period = value;
    load(keepData: false);
  }
}
