import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api.dart';
import '../../../core/dates.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../../../l10n/l10n.dart';
import '../../auth/presentation/auth_cubit.dart';
import '../../auth/presentation/sign_in_page.dart';
import '../../bookings/presentation/book_page.dart';
import '../domain/car.dart';
import 'car_art.dart';
import 'weave_calendar.dart';

class CarPage extends StatefulWidget {
  const CarPage({super.key, required this.car, this.period});
  final Car car;
  final Period? period;

  @override
  State<CarPage> createState() => _CarPageState();
}

class _CarPageState extends State<CarPage> {
  late Car _car = widget.car;
  late ({DateTime? from, DateTime? to}) _selected = (from: widget.period?.from, to: widget.period?.to);

  Future<void> _refresh() async {
    try {
      final fresh = await context.read<CarRepository>().get(_car.id);
      if (!mounted) return;
      setState(() {
        _car = fresh;
        final (:from, :to) = _selected;
        if (from != null && to != null && fresh.booked.any(Period(from, to).overlaps)) {
          _selected = (from: null, to: null);
        }
      });
    } on ApiFailure catch (e) {
      if (mounted) context.say(context.failure(e.code));
    }
  }

  Future<void> _book(Period period) async {
    if (context.read<AuthCubit>().state.user == null) {
      final signedIn = await context.push<bool>(const SignInPage());
      if (signedIn != true || !mounted) return;
    }
    if (context.read<AuthCubit>().state.user?.isCompany ?? true) {
      context.say(context.t.companyCannotBook);
      return;
    }
    // False means the dates were taken in the meantime.
    final done = await context.push<bool>(BookPage(car: _car, period: period));
    if (done == false) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final car = _car;
    final cloth = Cloth.of(car.companyId);
    final (:from, :to) = _selected;
    final period = from != null && to != null ? Period(from, to) : null;
    final light = ThemeData.estimateBrightnessForColor(cloth.field) == Brightness.light;
    return AnnotatedRegion(
      value: light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Stack(
              children: [
                CarScene(
                  category: car.category,
                  cloth: cloth,
                  height: 236 + MediaQuery.paddingOf(context).top,
                  road: 44,
                ),
                SafeArea(child: BackButton(color: light ? Tones.ink : Colors.white)),
              ],
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(car.name, style: context.text.displaySmall),
                      const SizedBox(height: 6),
                      Text(
                        '${car.companyName}, ${car.year}',
                        style: context.text.bodyLarge?.copyWith(color: Tones.quiet),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 22,
                        runSpacing: 12,
                        children: [
                          _Spec(HugeIcons.strokeRoundedCar01, car.category.label(t)),
                          _Spec(HugeIcons.strokeRoundedUserMultiple, t.seats(car.seats)),
                          _Spec(HugeIcons.strokeRoundedSteering, car.automatic ? t.automatic : t.manual),
                          if (car.fourByFour) _Spec(HugeIcons.strokeRoundedMountain, t.fourByFour),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(t.drawingNote, style: context.text.bodySmall?.copyWith(color: Tones.quiet)),
                      const SizedBox(height: 26),
                      WeaveCalendar(
                        cloth: cloth,
                        booked: car.booked,
                        from: from,
                        to: to,
                        onDay: (d) => setState(() => _selected = selectDay(_selected, d, car.booked)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Material(
          color: Colors.white,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          period == null
                              ? t.perDay(context.usd(car.usdPerDay))
                              : context.usd(car.usdPerDay * period.days),
                          style: context.text.headlineSmall,
                        ),
                        Text(
                          period == null
                              ? (from == null ? t.tapPickup : t.tapReturn)
                              : '${context.range(period)}, ${t.days(period.days)}',
                          style: context.text.bodyMedium?.copyWith(color: Tones.quiet),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(onPressed: period == null ? null : () => _book(period), child: Text(t.book)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec(this.icon, this.label);
  final List<List<dynamic>> icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Ico(icon, color: Tones.camwood),
      Text(label, style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
    ],
  );
}

extension CategoryLabel on CarCategory {
  String label(L10n t) => switch (this) {
    CarCategory.suv => t.suv,
    CarCategory.sedan => t.sedan,
    CarCategory.pickup => t.pickup,
    CarCategory.minibus => t.minibus,
  };
}
