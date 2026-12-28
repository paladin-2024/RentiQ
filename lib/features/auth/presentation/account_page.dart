import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import 'auth_cubit.dart';
import 'sign_in_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final user = context.watch<AuthCubit>().state.user;
    return Scaffold(
      appBar: AppBar(title: Text(t.navAccount)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (user == null)
            Notice(
              icon3d: 'key',
              title: t.accountEmptyTitle,
              body: t.accountEmptyBody,
              action: t.signIn,
              onAction: () => context.push(const SignInPage()),
            )
          else ...[
            Text(user.companyName ?? user.fullName, style: context.text.headlineMedium),
            const SizedBox(height: 6),
            if (user.isCompany) Text(user.fullName, style: context.text.bodyLarge),
            Text(user.email, style: context.text.bodyLarge?.copyWith(color: Tones.quiet)),
            Text(user.phone, style: context.text.bodyLarge?.copyWith(color: Tones.quiet)),
          ],
          const SizedBox(height: 32),
          Text(t.language, style: context.text.titleLarge),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'fr', label: Text('Français')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {context.lang},
            onSelectionChanged: (s) => context.read<LocaleCubit>().choose(s.first),
          ),
          if (user != null) ...[
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: context.read<AuthCubit>().signOut,
              icon: const Ico(HugeIcons.strokeRoundedLogout03),
              label: Text(t.signOut),
            ),
          ],
        ],
      ),
    );
  }
}
