import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';

/// The next selection after tapping [day]. The first tap sets pickup, the second sets return.
/// A period that would cross a booking is never produced.
({DateTime? from, DateTime? to}) selectDay(({DateTime? from, DateTime? to}) now, DateTime day, List<Period> booked) {
  final taken = booked.any((p) => p.contains(day));
  final from = now.from;
  // The return day may be the day the next renter picks the car up.
  if (from != null && now.to == null && day.isAfter(from)) {
    if (!booked.any(Period(from, day).overlaps)) return (from: from, to: day);
  }
  return taken ? now : (from: day, to: null);
}

/// A month where booked days are woven in the company's cloth and free days are bare.
class WeaveCalendar extends StatefulWidget {
  const WeaveCalendar({super.key, required this.cloth, required this.booked, this.from, this.to, required this.onDay});
  final Cloth cloth;
  final List<Period> booked;
  final DateTime? from;
  final DateTime? to;
  final ValueChanged<DateTime> onDay;

  @override
  State<WeaveCalendar> createState() => _WeaveCalendarState();
}

class _WeaveCalendarState extends State<WeaveCalendar> {
  late DateTime _month = _monthOf(widget.from ?? today);

  static DateTime _monthOf(DateTime d) => DateTime.utc(d.year, d.month);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final first = _month;
    final length = DateTime.utc(first.year, first.month + 1, 0).day;
    final lead = first.weekday - 1; // weeks start on Monday
    final last = addDays(today, 365);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                toBeginningOfSentenceCase(DateFormat.yMMMM(context.lang).format(first)),
                style: context.text.titleLarge,
              ),
            ),
            IconButton(
              tooltip: t.previousMonth,
              onPressed: first.isAfter(today) ? () => _go(-1) : null,
              icon: const Ico(HugeIcons.strokeRoundedArrowLeft01),
            ),
            IconButton(
              tooltip: t.nextMonth,
              onPressed: DateTime.utc(first.year, first.month + 1).isAfter(last) ? null : () => _go(1),
              icon: const Ico(HugeIcons.strokeRoundedArrowRight01),
            ),
          ],
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      DateFormat.E(context.lang).format(DateTime.utc(2024, 1, 1 + i)).replaceAll('.', ''),
                      style: context.text.bodySmall?.copyWith(color: Tones.quiet, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (_, box) {
            final w = box.maxWidth / 7;
            const h = 50.0;
            return SizedBox(
              height: ((lead + length) / 7).ceil() * h,
              child: Stack(
                children: [
                  for (var n = 0; n < length; n++)
                    Positioned(
                      left: (lead + n) % 7 * w,
                      top: (lead + n) ~/ 7 * h,
                      width: w,
                      height: h,
                      child: _day(
                        context,
                        addDays(first, n),
                        last,
                        Offset((lead + n) % 7 * w, (lead + n) ~/ 7 * h),
                        Size(w, h),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            _legend(context, Weave(widget.cloth, width: 22, height: 22, tile: 11), t.legendBooked),
            _legend(
              context,
              const ColoredBox(color: Tones.raffia, child: SizedBox.square(dimension: 22)),
              t.legendYours,
            ),
          ],
        ),
      ],
    );
  }

  void _go(int months) => setState(() => _month = DateTime.utc(_month.year, _month.month + months));

  Widget _legend(BuildContext context, Widget swatch, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      swatch,
      Text(label, style: context.text.bodyMedium),
    ],
  );

  Widget _day(BuildContext context, DateTime d, DateTime last, Offset origin, Size size) {
    final t = context.t;
    final from = widget.from, to = widget.to;
    final open = !d.isBefore(today) && !d.isAfter(last);
    final taken = open && widget.booked.any((p) => p.contains(d));
    final mine = from != null && (d == from || (to != null && !d.isBefore(from) && !d.isAfter(to)));
    final edge = d == from || d == to;
    final number = Text(
      '${d.day}',
      style: context.text.titleMedium?.copyWith(
        fontWeight: mine ? FontWeight.w800 : FontWeight.w600,
        color: edge ? Tones.raffia : (open ? Tones.ink : Tones.quiet.withValues(alpha: .55)),
      ),
    );
    return Semantics(
      button: open,
      selected: mine,
      label: '${DateFormat.yMMMMd(context.lang).format(d)}${taken ? ', ${t.legendBooked}' : ''}',
      excludeSemantics: true,
      onTap: open ? () => widget.onDay(d) : null,
      child: InkWell(
        onTap: open ? () => widget.onDay(d) : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (taken) Weave(widget.cloth, width: size.width, height: size.height, origin: origin),
            if (mine && !edge) const Positioned.fill(child: ColoredBox(color: Tones.raffia)),
            if (edge) const Positioned.fill(child: ColoredBox(color: Tones.ink)),
            if (taken && !mine)
              Container(
                width: 28,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
                child: number,
              )
            else
              number,
          ],
        ),
      ),
    );
  }
}
