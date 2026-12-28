import '../../../core/loadable.dart';
import '../domain/booking.dart';

class TripsCubit extends LoadCubit<List<Booking>> {
  TripsCubit(this._bookings);
  final BookingRepository _bookings;

  @override
  Future<List<Booking>> fetch() => _bookings.mine();

  /// Reloads even on failure, since the usual cause is an outdated list.
  Future<void> cancel(int id) => _bookings.cancel(id).whenComplete(load);
}
