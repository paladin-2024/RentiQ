import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/loadable.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/weave.dart';
import '../../auth/domain/auth.dart';
import '../../auth/presentation/sign_in_page.dart';
import '../domain/car.dart';
import 'car_art.dart';
import 'car_page.dart';
import 'explore_cubit.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  CarCategory? _category;

  Future<void> _pickDates(ExploreCubit cubit) async {
    final old = cubit.period;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: addDays(today, 365),
      initialDateRange: old == null ? null : DateTimeRange(start: old.from, end: old.to),
      helpText: context.t.pickDates,
    );
    if (picked == null) return;
    final from = dateOnly(picked.start), to = dateOnly(picked.end);
    cubit.setPeriod(Period(from, to == from ? addDays(from, 1) : to));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<ExploreCubit>();
    final state = cubit.state;
    final cars = state.data?.where((c) => _category == null || c.category == _category).toList();
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: cubit.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(cubit: cubit, onPickDates: () => _pickDates(cubit)),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final c in [null, ...CarCategory.values])
                        ChoiceChip(
                          label: Text(c == null ? t.allCars : c.label(t)),
                          selected: _category == c,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _category == c ? Colors.white : Tones.ink,
                          ),
                          onSelected: (_) => setState(() => _category = c),
                        ),
                    ],
                  ),
                ),
              ),
              if (state.error != null && cars != null)
                SliverToBoxAdapter(
                  child: StaleBanner(error: state.error!, onRetry: cubit.load),
                ),
              _results(context, cubit, state, cars),
            ],
          ),
        ),
      ),
    );
  }

  Widget _results(BuildContext context, ExploreCubit cubit, Loadable<List<Car>> state, List<Car>? cars) {
    final t = context.t;
    if (state.error != null && cars == null) {
      return SliverToBoxAdapter(
        child: Notice(
          icon3d: 'clock',
          title: t.loadFailedTitle,
          body: context.failure(state.error!),
          action: t.retry,
          onAction: cubit.load,
        ),
      );
    }
    if (cars == null) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (cars.isEmpty) {
      return SliverToBoxAdapter(
        child: Notice(
          icon3d: 'map_pin',
          title: t.noCarsTitle,
          body: t.noCarsBody,
          action: _category == null ? null : t.allCars,
          onAction: () => setState(() => _category = null),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 460,
          mainAxisExtent: 180 + MediaQuery.textScalerOf(context).scale(cubit.period == null ? 72 : 98),
          crossAxisSpacing: 24,
          mainAxisSpacing: 20,
        ),
        itemCount: cars.length,
        itemBuilder: (_, i) => CarTile(car: cars[i], period: cubit.period),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.cubit, required this.onPickDates});
  final ExploreCubit cubit;
  final VoidCallback onPickDates;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final period = cubit.period;
    return Column(
      children: [
        Container(
          color: Tones.camwood,
          width: double.infinity,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('RentiQ', style: context.text.headlineSmall?.copyWith(color: Tones.raffia)),
                            const SizedBox(height: 18),
                            Text(t.exploreTitle, style: context.text.displaySmall?.copyWith(color: Colors.white)),
                          ],
                        ),
                      ),
                      const Icon3d('map_pin', size: 124),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      children: [
                        Row(
                          spacing: 10,
                          children: [
                            for (final city in City.values)
                              Expanded(
                                child: _HeaderButton(
                                  label: city.label,
                                  selected: cubit.city == city,
                                  onTap: () => cubit.setCity(city),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onPickDates,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 56),
                              child: Row(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 14),
                                    child: Ico(HugeIcons.strokeRoundedCalendar03, color: Tones.camwood),
                                  ),
                                  Expanded(
                                    child: Text(
                                      period == null
                                          ? t.chooseDates
                                          : '${context.range(period)}  (${t.days(period.days)})',
                                      style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if (period != null)
                                    IconButton(
                                      tooltip: t.clearDates,
                                      onPressed: () => cubit.setPeriod(null),
                                      icon: const Ico(HugeIcons.strokeRoundedCancel01, size: 20),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Weave(Cloth.of(4), height: 22),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: selected ? Tones.raffia : Tones.camwoodDeep,
        foregroundColor: selected ? Tones.ink : Colors.white,
      ),
      onPressed: onTap,
      child: Text(label),
    ),
  );
}

class CarTile extends StatelessWidget {
  const CarTile({super.key, required this.car, this.period});
  final Car car;
  final Period? period;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final taken = !car.available;
    return InkWell(
      onTap: () async {
        final cubit = context.read<ExploreCubit>();
        await context.push<void>(CarPage(car: car, period: taken ? null : period));
        await cubit.load(); // the renter may have just booked it
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: CarScene(category: car.category, cloth: Cloth.of(car.companyId), height: 160, muted: taken),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(car.name, style: context.text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(t.perDay(context.usd(car.usdPerDay)), style: context.text.titleLarge),
                  Text(context.cdf(car.cdfPerDay), style: context.text.bodyMedium?.copyWith(color: Tones.quiet)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${car.companyName}, ${t.seats(car.seats)}',
            style: context.text.bodyMedium?.copyWith(color: Tones.quiet),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (period != null) ...[
            const SizedBox(height: 4),
            Row(
              spacing: 6,
              children: [
                Ico(
                  taken ? HugeIcons.strokeRoundedCancel01 : HugeIcons.strokeRoundedCheckmarkCircle02,
                  size: 18,
                  color: taken ? Tones.camwood : Tones.palm,
                ),
                Flexible(
                  child: Text(
                    taken ? t.takenOnDates : t.freeOnDates,
                    style: context.text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: taken ? Tones.camwood : Tones.palm,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
