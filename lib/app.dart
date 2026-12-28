import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'core/ui.dart';
import 'features/auth/domain/auth.dart';
import 'features/auth/presentation/account_page.dart';
import 'features/auth/presentation/auth_cubit.dart';
import 'features/auth/presentation/sign_in_page.dart';
import 'features/bookings/domain/booking.dart';
import 'features/bookings/presentation/trips_cubit.dart';
import 'features/bookings/presentation/trips_page.dart';
import 'features/cars/domain/car.dart';
import 'features/cars/presentation/explore_cubit.dart';
import 'features/cars/presentation/explore_page.dart';
import 'features/company/presentation/company_cubit.dart';
import 'features/company/presentation/fleet_page.dart';
import 'features/company/presentation/planning_page.dart';
import 'features/company/presentation/requests_page.dart';
import 'l10n/l10n.dart';

/// Null follows the device, which falls back to French.
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit([super.initial]);
  static const _storage = FlutterSecureStorage();

  Future<void> restore() async {
    final code = await _storage.read(key: 'locale').onError((_, _) => null);
    if (code != null) emit(Locale(code));
  }

  Future<void> choose(String code) async {
    emit(Locale(code));
    await _storage.write(key: 'locale', value: code);
  }
}

class RentiqApp extends StatelessWidget {
  const RentiqApp({super.key, required this.auth, required this.cars, required this.bookings, required this.locale});
  final AuthRepository auth;
  final CarRepository cars;
  final BookingRepository bookings;
  final LocaleCubit locale;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: cars),
      RepositoryProvider.value(value: bookings),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(auth)..restore()),
        BlocProvider.value(value: locale),
      ],
      child: BlocBuilder<LocaleCubit, Locale?>(
        builder: (context, locale) => MaterialApp(
          title: 'RentiQ',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: locale,
          supportedLocales: const [Locale('fr'), Locale('en')],
          localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
          home: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              if (!state.ready) return const ColoredBox(color: Tones.camwood);
              // A new key per account, so nothing from the last session stays on screen.
              return state.user?.isCompany ?? false ? CompanyShell(key: ValueKey(state.user!.id)) : const RenterShell();
            },
          ),
        ),
      ),
    ),
  );
}

typedef _Destination = ({List<List<dynamic>> icon, String label, Widget page});

class _Shell extends StatelessWidget {
  const _Shell({required this.index, required this.onSelect, required this.destinations});
  final int index;
  final ValueChanged<int> onSelect;
  final List<_Destination> destinations;

  @override
  Widget build(BuildContext context) {
    final page = IndexedStack(index: index, children: [for (final d in destinations) d.page]);
    if (MediaQuery.sizeOf(context).width >= 720) {
      return Material(
        child: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: index,
                onDestinationSelected: onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations) NavigationRailDestination(icon: Ico(d.icon), label: Text(d.label)),
                ],
              ),
            ),
            Expanded(child: page),
          ],
        ),
      );
    }
    return Scaffold(
      body: page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onSelect,
        destinations: [for (final d in destinations) NavigationDestination(icon: Ico(d.icon), label: d.label)],
      ),
    );
  }
}

class RenterShell extends StatefulWidget {
  const RenterShell({super.key});

  @override
  State<RenterShell> createState() => _RenterShellState();
}

class _RenterShellState extends State<RenterShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final user = context.watch<AuthCubit>().state.user;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (c) => ExploreCubit(c.read<CarRepository>())..load()),
        BlocProvider(
          key: ValueKey(user?.id),
          create: (c) {
            final trips = TripsCubit(c.read<BookingRepository>());
            if (user != null) trips.load();
            return trips;
          },
        ),
      ],
      child: Builder(
        builder: (context) => _Shell(
          index: _index,
          onSelect: (i) {
            setState(() => _index = i);
            if (i == 0) context.read<ExploreCubit>().load();
            if (i == 1 && user != null) context.read<TripsCubit>().load();
          },
          destinations: [
            (icon: HugeIcons.strokeRoundedSearch01, label: t.navExplore, page: const ExplorePage()),
            (
              icon: HugeIcons.strokeRoundedRoute01,
              label: t.navTrips,
              page: user == null
                  ? Scaffold(
                      body: Notice(
                        icon3d: 'travel',
                        title: t.tripsSignInTitle,
                        body: t.tripsSignInBody,
                        action: t.signIn,
                        onAction: () => context.push<bool>(const SignInPage()),
                      ),
                    )
                  : TripsPage(onExplore: () => setState(() => _index = 0)),
            ),
            (icon: HugeIcons.strokeRoundedUserCircle, label: t.navAccount, page: const AccountPage()),
          ],
        ),
      ),
    );
  }
}

class CompanyShell extends StatefulWidget {
  const CompanyShell({super.key});

  @override
  State<CompanyShell> createState() => _CompanyShellState();
}

class _CompanyShellState extends State<CompanyShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocProvider(
      create: (c) => CompanyCubit(c.read<CarRepository>(), c.read<BookingRepository>())..load(),
      child: Builder(
        builder: (context) => _Shell(
          index: _index,
          onSelect: (i) {
            setState(() => _index = i);
            if (i < 3) context.read<CompanyCubit>().load();
          },
          destinations: [
            (
              icon: HugeIcons.strokeRoundedCalendar03,
              label: t.navPlanning,
              page: PlanningPage(onAddCar: () => FleetPage.edit(context)),
            ),
            (icon: HugeIcons.strokeRoundedInbox, label: t.navRequests, page: const RequestsPage()),
            (icon: HugeIcons.strokeRoundedGarage, label: t.navFleet, page: const FleetPage()),
            (icon: HugeIcons.strokeRoundedUserCircle, label: t.navAccount, page: const AccountPage()),
          ],
        ),
      ),
    );
  }
}
