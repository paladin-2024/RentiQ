import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api.dart';
import '../../../core/dates.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../../cars/domain/car.dart';
import '../../cars/presentation/car_art.dart';
import '../domain/booking.dart';
import 'booking_tile.dart';

/// Review and send a booking request. Pops with `false` when the dates turned out to be taken.
class BookPage extends StatefulWidget {
  const BookPage({super.key, required this.car, required this.period});
  final Car car;
  final Period period;

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  var _payment = PaymentMethod.mpesa;
  var _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await context.read<BookingRepository>().create(widget.car.id, widget.period, _payment);
      if (!mounted) return;
      await Navigator.of(context)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => const BookedPage()), result: true);
    } on ApiFailure catch (e) {
      if (!mounted) return;
      // The request may have arrived even though the answer did not.
      context.say(e.code == 'NETWORK' ? context.t.bookingUnsure : context.failure(e.code));
      if (e.code == 'DATES_TAKEN') return Navigator.of(context).pop(false);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final car = widget.car, period = widget.period;
    return Scaffold(
      appBar: AppBar(title: Text(t.reviewTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: CarScene(category: car.category, cloth: Cloth.of(car.companyId), height: 130),
              ),
              const SizedBox(height: 16),
              Text(car.name, style: context.text.headlineMedium),
              Text(car.companyName, style: context.text.bodyLarge?.copyWith(color: Tones.quiet)),
              const SizedBox(height: 18),
              _Line(t.pickupDay, context.day(period.from)),
              _Line(t.returnDay, context.day(period.to)),
              _Line(t.days(period.days), '${t.perDay(context.usd(car.usdPerDay))} × ${period.days}'),
              const Divider(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(t.total, style: context.text.titleLarge)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(context.usd(car.usdPerDay * period.days), style: context.text.headlineMedium),
                      Text(
                        context.cdf(car.cdfPerDay * period.days),
                        style: context.text.bodyLarge?.copyWith(color: Tones.quiet),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(t.howPay, style: context.text.titleLarge),
              const SizedBox(height: 4),
              Text(t.payNote, style: context.text.bodyMedium?.copyWith(color: Tones.quiet)),
              const SizedBox(height: 8),
              RadioGroup<PaymentMethod>(
                groupValue: _payment,
                onChanged: (p) => setState(() => _payment = p!),
                child: Column(
                  children: [
                    for (final p in PaymentMethod.values)
                      RadioListTile(
                        value: p,
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.label(t), style: context.text.titleMedium),
                        secondary: Icon3d(p == PaymentMethod.cash ? 'wallet' : 'mobile', size: 44),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: BusyButton(label: t.sendRequest, busy: _busy, onPressed: _send),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: context.text.bodyLarge?.copyWith(color: Tones.quiet)),
        ),
        Text(value, style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class BookedPage extends StatelessWidget {
  const BookedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: Tones.camwood,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      const Icon3d('tick', size: 190),
                      const SizedBox(height: 28),
                      Text(
                        t.sentTitle,
                        textAlign: TextAlign.center,
                        style: context.text.displaySmall?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t.sentBody,
                        textAlign: TextAlign.center,
                        style: context.text.titleMedium?.copyWith(color: Tones.pale, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Tones.raffia, foregroundColor: Tones.ink),
                        onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                        child: Text(t.done),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Weave(Cloth.of(1), height: 64, tile: 20),
          ],
        ),
      ),
    );
  }
}
