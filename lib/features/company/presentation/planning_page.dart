import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../../bookings/domain/booking.dart';
import '../../bookings/presentation/booking_tile.dart';
import '../../cars/domain/car.dart';
import 'company_cubit.dart';
import 'requests_page.dart';

/// The fleet as a loom: one row per car, one column per day, bookings woven in.
class PlanningPage extends StatelessWidget {
  const PlanningPage({super.key, required this.onAddCar});
  final VoidCallback onAddCar;

  static const _days = 28;
  static const _dayWidth = 46.0;
  static const _nameWidth = 124.0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<CompanyCubit>();
    final rowHeight = MediaQuery.textScalerOf(context).scale(64);
    return Scaffold(
      appBar: AppBar(title: Text(t.navPlanning)),
      body: LoadView(
        state: cubit.state,
        onRetry: cubit.load,
        builder: (data) {
          if (data.cars.isEmpty) {
            return ListView(
              children: [
                Notice(icon3d: 'key', title: t.noFleetTitle, body: t.noFleetBody, action: t.addCar, onAction: onAddCar),
              ],
            );
          }
          final out = data.bookings
              .where((b) => b.status == BookingStatus.confirmed && b.period.contains(today))
              .length;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                child: Text(
                  t.carsOut(out, data.cars.length),
                  style: context.text.bodyLarge?.copyWith(color: Tones.quiet),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _nameWidth,
                    child: Column(
                      children: [
                        const SizedBox(height: 52),
                        for (final car in data.cars)
                          Container(
                            height: rowHeight,
                            padding: const EdgeInsets.only(left: 20, right: 8),
                            alignment: Alignment.centerLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  car.model,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.1),
                                ),
                                Text(
                                  car.plate,
                                  maxLines: 1,
                                  style: context.text.bodySmall?.copyWith(color: Tones.quiet),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: _days * _dayWidth,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 52,
                              child: Row(
                                children: [for (var i = 0; i < _days; i++) _dayHead(context, addDays(today, i))],
                              ),
                            ),
                            for (final car in data.cars)
                              _row(context, car, data.bookings.where((b) => b.carId == car.id && b.active), rowHeight),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    _legend(
                      context,
                      Weave(Cloth.of(data.cars.first.companyId), width: 22, height: 22, tile: 11),
                      t.statusConfirmed,
                    ),
                    _legend(
                      context,
                      const SizedBox.square(dimension: 22, child: DecoratedBox(decoration: _pendingBox)),
                      t.statusPending,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static const _pendingBox = BoxDecoration(
    color: Color(0xFFFCE9B8),
    border: Border.fromBorderSide(BorderSide(color: Color(0xFF8A5300), width: 1.5)),
  );

  Widget _legend(BuildContext context, Widget swatch, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      swatch,
      Text(label, style: context.text.bodyMedium),
    ],
  );

  Widget _dayHead(BuildContext context, DateTime d) {
    final isToday = d == today;
    final color = isToday ? Colors.white : Tones.ink;
    return Container(
      width: _dayWidth,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(color: isToday ? Tones.camwood : null, borderRadius: BorderRadius.circular(4)),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat.E(context.lang).format(d).replaceAll('.', ''),
              style: context.text.bodySmall?.copyWith(color: isToday ? Colors.white : Tones.quiet),
            ),
            Text(
              '${d.day}',
              style: context.text.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Car car, Iterable<Booking> bookings, double height) => SizedBox(
    height: height,
    child: Stack(
      children: [
        // Bare warp threads: one line per free day.
        for (var i = 0; i <= _days; i++)
          Positioned(
            left: i * _dayWidth,
            top: 0,
            bottom: 0,
            child: const ColoredBox(color: Tones.line, child: SizedBox(width: 1)),
          ),
        const Positioned(left: 0, right: 0, bottom: 0, child: Divider(height: 1)),
        for (final b in bookings)
          if (_span(b) case (final start, final end) when end > start)
            Positioned(
              left: start * _dayWidth,
              width: (end - start) * _dayWidth,
              top: 5,
              bottom: 5,
              child: Semantics(
                button: true,
                label: '${car.name}, ${context.range(b.period)}, ${b.contactName}',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => _open(context, b),
                  child: b.status == BookingStatus.pending
                      ? Container(
                          decoration: _pendingBox,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            b.contactName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall?.copyWith(color: Tones.ink, fontWeight: FontWeight.w600),
                          ),
                        )
                      : Weave(Cloth.of(car.companyId), origin: Offset(start * _dayWidth, 0)),
                ),
              ),
            ),
      ],
    ),
  );

  (int, int) _span(Booking b) =>
      (b.period.from.difference(today).inDays.clamp(0, _days), b.period.to.difference(today).inDays.clamp(0, _days));

  void _open(BuildContext context, Booking b) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: BookingTile(
          booking: b,
          actions: b.status == BookingStatus.pending
              ? answerButtons(context, b, onAnswered: () => Navigator.pop(sheet))
              : const [],
        ),
      ),
    ),
  );
}
