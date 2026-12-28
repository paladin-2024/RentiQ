import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api.dart';
import 'features/auth/data/api_auth_repository.dart';
import 'features/bookings/data/api_booking_repository.dart';
import 'features/cars/data/api_car_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = Api();
  final locale = LocaleCubit();
  await locale.restore();
  runApp(
    RentiqApp(
      auth: ApiAuthRepository(api),
      cars: ApiCarRepository(api),
      bookings: ApiBookingRepository(api),
      locale: locale,
    ),
  );
}
