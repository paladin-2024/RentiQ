import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api.dart';
import '../../../core/dates.dart';
import '../../../core/ui.dart';
import '../../bookings/domain/booking.dart';
import '../../bookings/presentation/booking_tile.dart';
import 'company_cubit.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<CompanyCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(t.navRequests)),
      body: LoadView(
        state: cubit.state,
        onRetry: cubit.load,
        builder: (data) {
          final pending = data.bookings.where((b) => b.status == BookingStatus.pending);
          final next = data.bookings.where((b) => b.status == BookingStatus.confirmed && b.period.to.isAfter(today));
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              if (pending.isEmpty) Notice(icon3d: 'calendar', title: t.noRequestsTitle, body: t.noRequestsBody),
              for (final b in pending) BookingTile(booking: b, actions: answerButtons(context, b)),
              if (next.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text(t.confirmedTitle, style: context.text.headlineSmall),
                for (final b in next) BookingTile(booking: b),
              ],
            ],
          );
        },
      ),
    );
  }
}

List<Widget> answerButtons(BuildContext context, Booking b, {VoidCallback? onAnswered}) {
  final t = context.t;
  final cubit = context.read<CompanyCubit>();
  final messenger = ScaffoldMessenger.of(context);
  Future<void> answer(bool accept) async {
    onAnswered?.call();
    String message;
    try {
      await cubit.answer(b.id, accept: accept);
      message = accept ? t.requestAccepted : t.requestDeclined;
    } on ApiFailure catch (e) {
      if (!messenger.mounted) return;
      message = messenger.context.failure(e.code);
    }
    if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  return [
    FilledButton(onPressed: () => answer(true), child: Text(t.accept)),
    OutlinedButton(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
      onPressed: () => answer(false),
      child: Text(t.decline),
    ),
  ];
}
