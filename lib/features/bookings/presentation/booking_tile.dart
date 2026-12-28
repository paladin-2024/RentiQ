import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../../../l10n/l10n.dart';
import '../../cars/presentation/car_art.dart';
import '../domain/booking.dart';

class BookingTile extends StatelessWidget {
  const BookingTile({super.key, required this.booking, this.actions = const []});
  final Booking booking;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = booking;
    final quiet = context.text.bodyMedium?.copyWith(color: Tones.quiet);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 116,
                  child: CarScene(
                    category: b.category,
                    cloth: Cloth.of(b.companyId),
                    height: 76,
                    road: 16,
                    muted: !b.active,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.carName, style: context.text.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      '${context.range(b.period)}, ${t.days(b.period.days)}',
                      style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    StatusLine(b.status),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('${context.usd(b.totalUsd)} (${context.cdf(b.totalCdf)}), ${b.payment.label(t)}', style: quiet),
          SelectableText('${b.contactName}, ${b.contactPhone}', style: quiet),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(spacing: 10, runSpacing: 10, children: actions),
            ),
        ],
      ),
    );
  }
}

class StatusLine extends StatelessWidget {
  const StatusLine(this.status, {super.key});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final (icon, color, label) = switch (status) {
      BookingStatus.pending => (HugeIcons.strokeRoundedClock01, const Color(0xFF8A5300), t.statusPending),
      BookingStatus.confirmed => (HugeIcons.strokeRoundedCheckmarkCircle02, Tones.palm, t.statusConfirmed),
      BookingStatus.declined => (HugeIcons.strokeRoundedCancel01, Tones.camwood, t.statusDeclined),
      BookingStatus.cancelled => (HugeIcons.strokeRoundedCancel01, Tones.quiet, t.statusCancelled),
      BookingStatus.expired => (HugeIcons.strokeRoundedClock01, Tones.quiet, t.statusExpired),
    };
    return Row(
      spacing: 6,
      children: [
        Ico(icon, size: 18, color: color),
        Flexible(
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

extension PaymentLabel on PaymentMethod {
  String label(L10n t) => switch (this) {
    PaymentMethod.mpesa => 'M-Pesa',
    PaymentMethod.airtel => 'Airtel Money',
    PaymentMethod.orange => 'Orange Money',
    PaymentMethod.cash => t.cash,
  };
}
