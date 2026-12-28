import '../../../core/dates.dart';
import '../../cars/domain/car.dart';

enum BookingStatus { pending, confirmed, declined, cancelled, expired }

enum PaymentMethod { mpesa, airtel, orange, cash }

class Booking {
  const Booking({
    required this.id,
    required this.carId,
    required this.carName,
    required this.category,
    required this.plate,
    required this.companyId,
    required this.contactName,
    required this.contactPhone,
    required this.period,
    required this.status,
    required this.payment,
    required this.totalUsd,
    required this.totalCdf,
  });
  final int id;
  final int carId;
  final String carName;
  final CarCategory category;
  final String plate;
  final int companyId;

  /// The company when a renter is looking, the renter when a company is.
  final String contactName;
  final String contactPhone;
  final Period period;
  final BookingStatus status;
  final PaymentMethod payment;
  final num totalUsd;
  final num totalCdf;

  /// Still holds the car.
  bool get active => status == BookingStatus.pending || status == BookingStatus.confirmed;

  bool canCancelOn(DateTime day) =>
      status == BookingStatus.pending || (status == BookingStatus.confirmed && period.from.isAfter(day));
}

abstract interface class BookingRepository {
  Future<Booking> create(int carId, Period period, PaymentMethod payment);
  Future<List<Booking>> mine();
  Future<void> cancel(int id);
  Future<List<Booking>> forCompany();
  Future<void> answer(int id, {required bool accept});
}
