import '../../../core/dates.dart';
import '../../auth/domain/auth.dart';

enum CarCategory { suv, sedan, pickup, minibus }

class Car {
  const Car({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.make,
    required this.model,
    required this.year,
    required this.category,
    required this.seats,
    required this.automatic,
    required this.fourByFour,
    required this.plate,
    required this.listed,
    required this.usdPerDay,
    required this.cdfPerDay,
    required this.available,
    required this.booked,
  });
  final int id;
  final int companyId;
  final String companyName;
  final String make;
  final String model;
  final int year;
  final CarCategory category;
  final int seats;
  final bool automatic;
  final bool fourByFour;
  final String plate;
  final bool listed;
  final num usdPerDay;
  final num cdfPerDay;

  /// Free for the whole period that was searched.
  final bool available;
  final List<Period> booked;

  String get name => '$make $model';
}

/// What a company enters for one of its cars.
class CarDetails {
  const CarDetails({
    required this.make,
    required this.model,
    required this.year,
    required this.category,
    required this.seats,
    required this.automatic,
    required this.fourByFour,
    required this.plate,
    required this.usdPerDay,
    required this.listed,
  });
  final String make;
  final String model;
  final int year;
  final CarCategory category;
  final int seats;
  final bool automatic;
  final bool fourByFour;
  final String plate;
  final num usdPerDay;
  final bool listed;
}

abstract interface class CarRepository {
  Future<List<Car>> search(City city, Period? period);
  Future<Car> get(int id);

  /// The signed-in company's cars, including unlisted ones.
  Future<List<Car>> fleet();

  /// Adds a car, or replaces the one with [id].
  Future<void> save(CarDetails details, {int? id});
}
