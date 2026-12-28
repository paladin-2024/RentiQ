import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api.dart';
import '../../../core/dates.dart';
import '../../../core/ui.dart';
import '../domain/booking.dart';
import 'booking_tile.dart';
import 'trips_cubit.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key, required this.onExplore});
  final VoidCallback onExplore;

  Future<void> _cancel(BuildContext context, Booking b) async {
    final t = context.t;
    final cubit = context.read<TripsCubit>();
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.cancelTitle),
        content: Text(t.cancelBody(b.carName, context.range(b.period))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t.keepBooking)),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(t.cancelBooking)),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await cubit.cancel(b.id);
      if (context.mounted) context.say(t.bookingCancelled);
    } on ApiFailure catch (e) {
      if (context.mounted) context.say(context.failure(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<TripsCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(t.navTrips)),
      body: LoadView(
        state: cubit.state,
        onRetry: cubit.load,
        builder: (bookings) {
          bool current(Booking b) => b.active && b.period.to.isAfter(today);
          final now = bookings.where(current).toList().reversed; // soonest first
          final past = bookings.where((b) => !current(b));
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              if (now.isEmpty)
                Notice(
                  icon3d: 'travel',
                  title: t.noTripsTitle,
                  body: t.noTripsBody,
                  action: t.findCar,
                  onAction: onExplore,
                ),
              for (final b in now)
                BookingTile(
                  booking: b,
                  actions: [
                    if (b.canCancelOn(today))
                      OutlinedButton(onPressed: () => _cancel(context, b), child: Text(t.cancelBooking)),
                  ],
                ),
              if (past.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text(t.pastTrips, style: context.text.headlineSmall),
                for (final b in past) BookingTile(booking: b),
              ],
            ],
          );
        },
      ),
    );
  }
}
