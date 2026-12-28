import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'dates.dart';
import 'loadable.dart';
import 'theme.dart';

export 'package:hugeicons/hugeicons.dart' show HugeIcons;

extension ContextX on BuildContext {
  L10n get t => L10n.of(this);
  TextTheme get text => Theme.of(this).textTheme;
  String get lang => Localizations.localeOf(this).languageCode;

  void say(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<T?> push<T>(Widget page) => Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));

  String usd(num v) {
    final n = NumberFormat.decimalPattern(lang).format(v);
    return lang == 'fr' ? '$n\u00a0\$' : '\$$n';
  }

  String cdf(num v) => '${NumberFormat.decimalPattern(lang).format(v)}\u00a0FC'.replaceAll('\u202f', '\u00a0');

  String day(DateTime d) => DateFormat.MMMd(lang).format(d);
  String range(Period p) => '${day(p.from)} – ${day(p.to)}';

  String failure(String code) => switch (code) {
    'NETWORK' => t.errorNetwork,
    'SESSION_EXPIRED' => t.errorSession,
    'BAD_CREDENTIALS' => t.errorCredentials,
    'EMAIL_TAKEN' => t.errorEmailTaken,
    'DATES_TAKEN' => t.errorDatesTaken,
    'INVALID_DATES' => t.errorInvalidDates,
    'BOOKING_CLOSED' => t.errorBookingClosed,
    'PLATE_TAKEN' => t.errorPlateTaken,
    'NOT_FOUND' => t.errorNotFound,
    _ => t.errorUnknown,
  };
}

class Ico extends StatelessWidget {
  const Ico(this.icon, {super.key, this.size = 22, this.color});
  final List<List<dynamic>> icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      HugeIcon(icon: icon, size: size, strokeWidth: 1.8, color: color ?? IconTheme.of(context).color ?? Tones.ink);
}

/// A 3D illustration from 3dicons.co (CC0). Decorative, so hidden from screen readers.
class Icon3d extends StatelessWidget {
  const Icon3d(this.name, {super.key, this.size = 120});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons3d/$name.webp',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// Empty and error states: what happened, and what to do next.
class Notice extends StatelessWidget {
  const Notice({super.key, required this.icon3d, required this.title, required this.body, this.action, this.onAction});
  final String icon3d;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon3d(icon3d, size: 132),
            const SizedBox(height: 20),
            Text(title, style: context.text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              body,
              style: context.text.bodyLarge?.copyWith(color: Tones.quiet),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(action!)),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Shows loading, failure or content for a list. Failure after a first load keeps the list.
class LoadView<T> extends StatelessWidget {
  const LoadView({super.key, required this.state, required this.onRetry, required this.builder});
  final Loadable<T> state;
  final Future<void> Function() onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final data = state.data;
    if (data == null) {
      return state.error == null
          ? const Center(child: CircularProgressIndicator())
          : Notice(
              icon3d: 'clock',
              title: context.t.loadFailedTitle,
              body: context.failure(state.error!),
              action: context.t.retry,
              onAction: onRetry,
            );
    }
    return Column(
      children: [
        if (state.error != null) StaleBanner(error: state.error!, onRetry: onRetry),
        Expanded(
          child: RefreshIndicator(onRefresh: onRetry, child: builder(data)),
        ),
      ],
    );
  }
}

/// Says that the content below is from an earlier load.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.error, required this.onRetry});
  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Material(
    color: Tones.raffia,
    child: ListTile(
      dense: true,
      textColor: Tones.ink,
      title: Text(context.failure(error)),
      trailing: TextButton(onPressed: onRetry, child: Text(context.t.retry)),
    ),
  );
}

class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.busy, required this.onPressed});
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: busy
        ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, semanticsLabel: label))
        : Text(label, textAlign: TextAlign.center),
  );
}
