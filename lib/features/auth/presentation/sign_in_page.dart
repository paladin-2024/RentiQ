import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../domain/auth.dart';
import 'auth_cubit.dart';

enum _Mode { signIn, renter, company }

/// Pops with `true` once signed in.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _company = TextEditingController(), _phone = TextEditingController();
  final _email = TextEditingController(), _password = TextEditingController();
  var _mode = _Mode.signIn;
  var _city = City.goma;
  var _hidden = true;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _company, _phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthCubit>();
    try {
      if (_mode == _Mode.signIn) {
        await auth.signIn(_email.text.trim(), _password.text);
      } else {
        final company = _mode == _Mode.company;
        await auth.register(
          Registration(
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            password: _password.text,
            companyName: company ? _company.text.trim() : null,
            companyCity: company ? _city : null,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = context.failure(e.code);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final isNew = _mode != _Mode.signIn;
    String? required(String? v) => v == null || v.trim().isEmpty ? t.fieldRequired : null;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Tones.camwood,
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(4),
                      child: BackButton(color: Colors.white),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 16, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isNew ? t.createAccountTitle : t.signInTitle,
                              style: context.text.displaySmall?.copyWith(color: Colors.white),
                            ),
                          ),
                          const Icon3d('key', size: 124),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Weave(Cloth.of(4), height: 22),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: Form(
                    key: _form,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          if (isNew)
                            SegmentedButton<_Mode>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(value: _Mode.renter, label: Text(t.iRent)),
                                ButtonSegment(value: _Mode.company, label: Text(t.iOwnCompany)),
                              ],
                              selected: {_mode},
                              onSelectionChanged: (s) => setState(() => _mode = s.first),
                            ),
                          if (_mode == _Mode.company) ...[
                            TextFormField(
                              controller: _company,
                              decoration: InputDecoration(labelText: t.companyName),
                              textCapitalization: TextCapitalization.words,
                              maxLength: 80,
                              validator: required,
                            ),
                            DropdownButtonFormField<City>(
                              initialValue: _city,
                              decoration: InputDecoration(labelText: t.city),
                              items: [for (final c in City.values) DropdownMenuItem(value: c, child: Text(c.label))],
                              onChanged: (c) => _city = c!,
                            ),
                          ],
                          if (isNew) ...[
                            TextFormField(
                              controller: _name,
                              decoration: InputDecoration(labelText: t.fullName),
                              textCapitalization: TextCapitalization.words,
                              autofillHints: const [AutofillHints.name],
                              validator: required,
                            ),
                            TextFormField(
                              controller: _phone,
                              decoration: InputDecoration(labelText: t.phone, hintText: '+243'),
                              keyboardType: TextInputType.phone,
                              autofillHints: const [AutofillHints.telephoneNumber],
                              validator: required,
                            ),
                          ],
                          TextFormField(
                            controller: _email,
                            decoration: InputDecoration(labelText: t.email),
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            validator: (v) => (v ?? '').contains('@') ? null : t.emailInvalid,
                          ),
                          TextFormField(
                            controller: _password,
                            obscureText: _hidden,
                            decoration: InputDecoration(
                              labelText: t.password,
                              helperText: isNew ? t.passwordRule : null,
                              suffixIcon: IconButton(
                                tooltip: _hidden ? t.showPassword : t.hidePassword,
                                onPressed: () => setState(() => _hidden = !_hidden),
                                icon: Ico(_hidden ? HugeIcons.strokeRoundedView : HugeIcons.strokeRoundedViewOff),
                              ),
                            ),
                            autofillHints: [isNew ? AutofillHints.newPassword : AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) => isNew && (v ?? '').length < 8 ? t.passwordRule : required(v),
                          ),
                          if (_error != null)
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _error!,
                                style: context.text.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.error),
                              ),
                            ),
                          BusyButton(label: isNew ? t.createAccount : t.signIn, busy: _busy, onPressed: _submit),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _mode = isNew ? _Mode.signIn : _Mode.renter;
                                    _error = null;
                                  }),
                            child: Text(isNew ? t.haveAccount : t.noAccount),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension CityLabel on City {
  String get label => switch (this) {
    City.goma => 'Goma',
    City.kinshasa => 'Kinshasa',
  };
}
