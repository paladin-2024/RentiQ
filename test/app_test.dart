import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentiq/app.dart';
import 'package:rentiq/core/api.dart';
import 'package:rentiq/features/auth/domain/auth.dart';
import 'package:rentiq/features/bookings/domain/booking.dart';
import 'package:rentiq/features/cars/domain/car.dart';

import 'fakes.dart';

void main() {
  final prado = car(1, 1, 'Nyiragongo Auto', 'Toyota', 'Prado', CarCategory.suv, 7, 120);

  Future<void> start(WidgetTester tester, {User? user, FakeCars? cars, FakeBookings? bookings}) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RentiqApp(
        auth: FakeAuth(user),
        cars: cars ?? FakeCars([prado]),
        bookings: bookings ?? FakeBookings(),
        locale: LocaleCubit(const Locale('en')),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the car and picks the 10th to the 13th of next month.
  Future<void> pickDates(WidgetTester tester) async {
    await tester.tap(find.text('Toyota Prado'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Next month'));
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('13'));
    await tester.tap(find.text('10'));
    await tester.pump();
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book'));
    await tester.pumpAndSettle();
  }

  testWidgets('a visitor signs in on the way to booking', (tester) async {
    final bookings = FakeBookings();
    await start(tester, bookings: bookings);
    await pickDates(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'client@rentiq.test');
    await tester.enterText(find.byType(EditableText).last, 'wrong');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, 'rentiq-demo');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('\$360'), findsOneWidget);
    await tester.ensureVisible(find.text('Airtel Money'));
    await tester.tap(find.text('Airtel Money'));
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();

    expect(find.text('Request sent'), findsOneWidget);
    final (carId, period, payment) = bookings.created.single;
    expect((carId, period.days, period.from.day, payment), (1, 3, 10, PaymentMethod.airtel));
  });

  testWidgets('a renter beaten to the dates goes back to the calendar', (tester) async {
    await start(tester, user: renter, bookings: FakeBookings()..failure = const ApiFailure('DATES_TAKEN'));
    await pickDates(tester);
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();
    expect(find.text('Those dates were just taken. Choose others.'), findsOneWidget);
    expect(find.byTooltip('Next month'), findsOneWidget);
  });

  testWidgets('a failed search offers a retry that works', (tester) async {
    final cars = FakeCars([prado])..failure = const ApiFailure('NETWORK');
    await start(tester, cars: cars);
    cars.failure = null;
    await tester.ensureVisible(find.text('Try again'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Toyota Prado'), findsOneWidget);
  });

  testWidgets('a company accepts a request from the schedule', (tester) async {
    final bookings = FakeBookings([booking(5, prado, inDays(1, 4), BookingStatus.pending, contact: 'Neema')]);
    await start(tester, user: agent, bookings: bookings);
    await tester.tap(find.text('Neema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept').last);
    await tester.pumpAndSettle();
    expect(bookings.answered, [(5, true)]);
    expect(find.text('Request accepted'), findsOneWidget);
  });
}
