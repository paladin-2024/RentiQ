import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../../cars/domain/car.dart';
import '../../cars/presentation/car_art.dart';
import '../../cars/presentation/car_page.dart';
import 'company_cubit.dart';

class FleetPage extends StatelessWidget {
  const FleetPage({super.key});

  static void edit(BuildContext context, [Car? car]) => context.push<void>(
    BlocProvider.value(
      value: context.read<CompanyCubit>(),
      child: CarFormPage(car: car),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<CompanyCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(t.navFleet)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(context),
        icon: const Ico(HugeIcons.strokeRoundedAdd01, color: Colors.white),
        label: Text(t.addCar),
      ),
      body: LoadView(
        state: cubit.state,
        onRetry: cubit.load,
        builder: (data) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            if (data.cars.isEmpty) Notice(icon3d: 'key', title: t.noFleetTitle, body: t.noFleetBody),
            for (final car in data.cars)
              InkWell(
                onTap: () => edit(context, car),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 116,
                          child: CarScene(
                            category: car.category,
                            cloth: Cloth.of(car.companyId),
                            height: 76,
                            road: 16,
                            muted: !car.listed,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(car.name, style: context.text.titleLarge),
                            const SizedBox(height: 4),
                            Text(
                              '${car.plate}, ${t.perDay(context.usd(car.usdPerDay))}',
                              style: context.text.bodyMedium?.copyWith(color: Tones.quiet),
                            ),
                            if (!car.listed)
                              Text(t.hiddenCar, style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const Ico(HugeIcons.strokeRoundedArrowRight01, color: Tones.quiet),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CarFormPage extends StatefulWidget {
  const CarFormPage({super.key, this.car});
  final Car? car;

  @override
  State<CarFormPage> createState() => _CarFormPageState();
}

class _CarFormPageState extends State<CarFormPage> {
  final _form = GlobalKey<FormState>();
  late final _make = TextEditingController(text: widget.car?.make);
  late final _model = TextEditingController(text: widget.car?.model);
  late final _year = TextEditingController(text: widget.car?.year.toString());
  late final _seats = TextEditingController(text: '${widget.car?.seats ?? 5}');
  late final _plate = TextEditingController(text: widget.car?.plate);
  late final _price = TextEditingController(text: widget.car?.usdPerDay.toString());
  late var _category = widget.car?.category ?? CarCategory.suv;
  late var _automatic = widget.car?.automatic ?? true;
  late var _fourByFour = widget.car?.fourByFour ?? false;
  late var _listed = widget.car?.listed ?? true;
  var _busy = false;

  @override
  void dispose() {
    for (final c in [_make, _model, _year, _seats, _plate, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  // A French keyboard types a decimal comma.
  num? get _usd => num.tryParse(_price.text.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<CompanyCubit>().save(
        id: widget.car?.id,
        CarDetails(
          make: _make.text.trim(),
          model: _model.text.trim(),
          year: int.parse(_year.text),
          category: _category,
          seats: int.parse(_seats.text),
          automatic: _automatic,
          fourByFour: _fourByFour,
          plate: _plate.text.trim(),
          usdPerDay: _usd!,
          listed: _listed,
        ),
      );
      if (!mounted) return;
      context.say(context.t.carSaved);
      Navigator.of(context).pop();
    } on ApiFailure catch (e) {
      if (!mounted) return;
      context.say(context.failure(e.code));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    String? required(String? v) => v == null || v.trim().isEmpty ? t.fieldRequired : null;
    FormFieldValidator<String> between(int min, int max) => (v) {
      final n = int.tryParse(v ?? '');
      return n == null || n < min || n > max ? t.numberBetween(min, max) : null;
    };
    Widget text(TextEditingController c, String label, {int max = 40, FormFieldValidator<String>? check}) =>
        TextFormField(
          controller: c,
          decoration: InputDecoration(labelText: label),
          textCapitalization: TextCapitalization.words,
          inputFormatters: [LengthLimitingTextInputFormatter(max)],
          validator: check ?? required,
        );
    Widget number(TextEditingController c, String label, FormFieldValidator<String> check) => TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: check,
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.car == null ? t.addCar : t.editCar)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  text(_make, t.make),
                  text(_model, t.model, max: 60),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(child: number(_year, t.year, between(1980, DateTime.now().year + 1))),
                      Expanded(child: number(_seats, t.seatCount, between(1, 60))),
                    ],
                  ),
                  DropdownButtonFormField<CarCategory>(
                    initialValue: _category,
                    decoration: InputDecoration(labelText: t.category),
                    items: [for (final c in CarCategory.values) DropdownMenuItem(value: c, child: Text(c.label(t)))],
                    onChanged: (c) => _category = c!,
                  ),
                  text(_plate, t.plate, max: 20),
                  TextFormField(
                    controller: _price,
                    decoration: InputDecoration(labelText: t.pricePerDay, suffixText: 'USD'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,5}([.,]\d{0,2})?'))],
                    validator: (_) => (_usd ?? 0) < 1 || _usd! > 10000 ? t.numberBetween(1, 10000) : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.automatic),
                    value: _automatic,
                    onChanged: (v) => setState(() => _automatic = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.fourByFour),
                    value: _fourByFour,
                    onChanged: (v) => setState(() => _fourByFour = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.showToRenters),
                    value: _listed,
                    onChanged: (v) => setState(() => _listed = v),
                  ),
                  BusyButton(label: t.saveCar, busy: _busy, onPressed: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
