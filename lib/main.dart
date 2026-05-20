import 'dart:math';

import 'package:flutter/material.dart';

import 'data/city_routes.dart';
import 'models/travel_models.dart';
import 'widgets/route_track.dart';

void main() {
  runApp(const RotaGarajiApp());
}

class RotaGarajiApp extends StatelessWidget {
  const RotaGarajiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rota Garaji',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090C10),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
          surface: const Color(0xFF101720),
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const RouteGarageScreen(),
    );
  }
}

class RouteGarageScreen extends StatefulWidget {
  const RouteGarageScreen({super.key});

  @override
  State<RouteGarageScreen> createState() => _RouteGarageScreenState();
}

class _RouteGarageScreenState extends State<RouteGarageScreen> {
  late TravelCity _city = travelCities.first;
  late CityRoute _selectedRoute = _city.routes.first;
  CityRoute? _generatedRoute;
  double _budgetCap = 2400;
  double _hours = 6;
  RoutePace _pace = RoutePace.balanced;
  int _generation = 0;

  List<CityRoute> get _visibleRoutes {
    final generated = _generatedRoute;
    return generated == null ? _city.routes : [generated, ..._city.routes];
  }

  void _selectCity(TravelCity city) {
    setState(() {
      _city = city;
      _selectedRoute = city.routes.first;
      _generatedRoute = null;
      _budgetCap = city.averageDailyBudget.toDouble();
      _hours = 6;
      _pace = RoutePace.balanced;
    });
  }

  void _generateRoute() {
    final random = Random(DateTime.now().millisecondsSinceEpoch + _generation);
    final uniqueStops = <String, RouteStop>{};
    for (final route in _city.routes) {
      for (final stop in route.stops) {
        uniqueStops[stop.name] = stop;
      }
    }

    final stops = uniqueStops.values.toList()..shuffle(random);
    final targetMinutes = (_hours * 60).round();
    final transitPerStop = switch (_pace) {
      RoutePace.chill => 12,
      RoutePace.balanced => 16,
      RoutePace.intense => 20,
    };
    final budgetLimit = _budgetCap.round();

    var totalCost = 160 + random.nextInt(180);
    var totalMinutes = 0;
    final picked = <RouteStop>[];

    for (final stop in stops) {
      final projectedCost = totalCost + stop.estimatedCost;
      final projectedMinutes = totalMinutes + stop.minutes + transitPerStop;
      final canFit = projectedCost <= budgetLimit && projectedMinutes <= targetMinutes;
      if (canFit) {
        picked.add(stop);
        totalCost = projectedCost;
        totalMinutes = projectedMinutes;
      }
      if (picked.length >= 6) {
        break;
      }
    }

    if (picked.length < 3) {
      final backupStops = stops.where((stop) => !picked.any((item) => item.name == stop.name)).toList()
        ..sort((a, b) => a.estimatedCost.compareTo(b.estimatedCost));
      for (final stop in backupStops) {
        picked.add(stop);
        totalCost += stop.estimatedCost;
        totalMinutes += stop.minutes + transitPerStop;
        if (picked.length >= 3) {
          break;
        }
      }
    }

    picked.sort((a, b) => a.minutes.compareTo(b.minutes));
    final routeNo = 100 + random.nextInt(899);
    final distance = 3.4 + picked.length * 2.15 + random.nextDouble() * 4;
    final difficulty = (picked.length + totalMinutes ~/ 150).clamp(1, 5).toInt();
    final tags = picked.map((stop) => stop.category).toSet().take(4).toList();

    setState(() {
      _generation += 1;
      _generatedRoute = CityRoute(
        id: 'generated-$_generation',
        title: 'Custom Heat $routeNo',
        mood: '${_pace.label} kurgu',
        description: '${_city.name} icinde butce ve sureye gore uretilmis dinamik rota.',
        distanceKm: distance,
        minutes: totalMinutes,
        budget: totalCost,
        difficulty: difficulty,
        pace: _pace,
        stops: picked,
        tags: tags,
        seed: routeNo,
      );
      _selectedRoute = _generatedRoute!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.72, -0.65),
            radius: 1.2,
            colors: [
              _city.deepAccent.withOpacity(0.55),
              const Color(0xFF090C10),
              const Color(0xFF05070A),
            ],
            stops: const [0, 0.48, 1],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 960;
              final content = wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 390,
                          child: _ControlPanel(
                            city: _city,
                            budgetCap: _budgetCap,
                            hours: _hours,
                            pace: _pace,
                            onCitySelected: _selectCity,
                            onBudgetChanged: (value) => setState(() => _budgetCap = value),
                            onHoursChanged: (value) => setState(() => _hours = value),
                            onPaceChanged: (pace) => setState(() => _pace = pace),
                            onGenerate: _generateRoute,
                          ),
                        ),
                        Expanded(
                          child: _RouteStage(
                            city: _city,
                            route: _selectedRoute,
                            routes: _visibleRoutes,
                            onRouteSelected: (route) => setState(() => _selectedRoute = route),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        _ControlPanel(
                          city: _city,
                          budgetCap: _budgetCap,
                          hours: _hours,
                          pace: _pace,
                          onCitySelected: _selectCity,
                          onBudgetChanged: (value) => setState(() => _budgetCap = value),
                          onHoursChanged: (value) => setState(() => _hours = value),
                          onPaceChanged: (pace) => setState(() => _pace = pace),
                          onGenerate: _generateRoute,
                          scrollable: false,
                        ),
                        const SizedBox(height: 16),
                        _RouteStage(
                          city: _city,
                          route: _selectedRoute,
                          routes: _visibleRoutes,
                          onRouteSelected: (route) => setState(() => _selectedRoute = route),
                          compact: true,
                        ),
                      ],
                    );

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: content,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ControlPanel extends StatelessWidget {
  const _ControlPanel({
    required this.city,
    required this.budgetCap,
    required this.hours,
    required this.pace,
    required this.onCitySelected,
    required this.onBudgetChanged,
    required this.onHoursChanged,
    required this.onPaceChanged,
    required this.onGenerate,
    this.scrollable = true,
  });

  final TravelCity city;
  final double budgetCap;
  final double hours;
  final RoutePace pace;
  final ValueChanged<TravelCity> onCitySelected;
  final ValueChanged<double> onBudgetChanged;
  final ValueChanged<double> onHoursChanged;
  final ValueChanged<RoutePace> onPaceChanged;
  final VoidCallback onGenerate;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final panel = Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GarageHeader(city: city),
          const SizedBox(height: 20),
          Text('Sehir sec', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in travelCities)
                _CityChip(
                  city: item,
                  selected: item.id == city.id,
                  onTap: () => onCitySelected(item),
                ),
            ],
          ),
          const SizedBox(height: 24),
          _GeneratorPanel(
            city: city,
            budgetCap: budgetCap,
            hours: hours,
            pace: pace,
            onBudgetChanged: onBudgetChanged,
            onHoursChanged: onHoursChanged,
            onPaceChanged: onPaceChanged,
            onGenerate: onGenerate,
          ),
        ],
      ),
    );

    if (!scrollable) {
      return panel;
    }

    return SingleChildScrollView(child: panel);
  }
}

class _GarageHeader extends StatelessWidget {
  const _GarageHeader({required this.city});

  final TravelCity city;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: city.accent.withOpacity(0.14),
                border: Border.all(color: city.accent.withOpacity(0.75)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.route_rounded, color: city.accent),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rota Garaji',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 0),
                  ),
                  Text('sehir ici rota secim terminali', style: TextStyle(color: Color(0xFF9EABB8))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          city.name,
          style: const TextStyle(fontSize: 42, height: 0.95, fontWeight: FontWeight.w900, letterSpacing: 0),
        ),
        const SizedBox(height: 8),
        Text(city.tagline, style: const TextStyle(color: Color(0xFFC9D3DE), height: 1.35)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: city.bestFor.map((label) => _MiniBadge(label: label, color: city.accent)).toList(),
        ),
      ],
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({
    required this.city,
    required this.selected,
    required this.onTap,
  });

  final TravelCity city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? city.accent.withOpacity(0.18) : const Color(0xFF111821),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 166,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? city.accent : const Color(0xFF263241)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_city_rounded, color: selected ? city.accent : const Color(0xFF91A0AE), size: 20),
              const SizedBox(height: 8),
              Text(city.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('${_money(city.averageDailyBudget)} / gun', style: const TextStyle(fontSize: 12, color: Color(0xFF91A0AE))),
            ],
          ),
        ),
      ),
    );
  }
}

class _GeneratorPanel extends StatelessWidget {
  const _GeneratorPanel({
    required this.city,
    required this.budgetCap,
    required this.hours,
    required this.pace,
    required this.onBudgetChanged,
    required this.onHoursChanged,
    required this.onPaceChanged,
    required this.onGenerate,
  });

  final TravelCity city;
  final double budgetCap;
  final double hours;
  final RoutePace pace;
  final ValueChanged<double> onBudgetChanged;
  final ValueChanged<double> onHoursChanged;
  final ValueChanged<RoutePace> onPaceChanged;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xE6111720),
        border: Border.all(color: const Color(0xFF263241)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded, color: city.accent),
              const SizedBox(width: 10),
              const Text('Rastgele rota uret', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 18),
          _SliderBlock(
            label: 'Butce limiti',
            valueLabel: _money(budgetCap.round()),
            value: budgetCap,
            min: 900,
            max: 5200,
            divisions: 43,
            color: city.accent,
            onChanged: onBudgetChanged,
          ),
          const SizedBox(height: 12),
          _SliderBlock(
            label: 'Sure',
            valueLabel: '${hours.toStringAsFixed(1)} saat',
            value: hours,
            min: 3,
            max: 10,
            divisions: 14,
            color: city.accent,
            onChanged: onHoursChanged,
          ),
          const SizedBox(height: 14),
          Text('Tempo', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<RoutePace>(
              showSelectedIcon: false,
              segments: [
                for (final item in RoutePace.values)
                  ButtonSegment(value: item, icon: Icon(item.icon), label: Text(item.label)),
              ],
              selected: {pace},
              onSelectionChanged: (selection) => onPaceChanged(selection.first),
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                side: MaterialStatePropertyAll(BorderSide(color: city.accent.withOpacity(0.55))),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: onGenerate,
              icon: const Icon(Icons.shuffle_rounded),
              label: const Text('Yeni rota olustur'),
              style: FilledButton.styleFrom(
                backgroundColor: city.accent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderBlock extends StatelessWidget {
  const _SliderBlock({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            Text(valueLabel, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            thumbColor: color,
            inactiveTrackColor: const Color(0xFF263241),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _RouteStage extends StatelessWidget {
  const _RouteStage({
    required this.city,
    required this.route,
    required this.routes,
    required this.onRouteSelected,
    this.compact = false,
  });

  final TravelCity city;
  final CityRoute route;
  final List<CityRoute> routes;
  final ValueChanged<CityRoute> onRouteSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final stage = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RouteToolbar(city: city, route: route),
        const SizedBox(height: 16),
        SizedBox(
          height: compact ? 250 : 310,
          child: RouteTrack(route: route, accent: city.accent),
        ),
        const SizedBox(height: 16),
        _StatsStrip(route: route, color: city.accent),
        const SizedBox(height: 16),
        _RoutePicker(
          city: city,
          selectedRoute: route,
          routes: routes,
          onRouteSelected: onRouteSelected,
        ),
        const SizedBox(height: 16),
        _StopList(route: route, color: city.accent),
      ],
    );

    if (compact) {
      return stage;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 18, 24, 24),
      child: stage,
    );
  }
}

class _RouteToolbar extends StatelessWidget {
  const _RouteToolbar({required this.city, required this.route});

  final TravelCity city;
  final CityRoute route;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xD60B1017),
        border: Border.all(color: city.accent.withOpacity(0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route.mood.toUpperCase(), style: TextStyle(color: city.accent, fontWeight: FontWeight.w800, fontSize: 12)),
                const SizedBox(height: 4),
                Text(route.title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 0)),
                const SizedBox(height: 6),
                Text(route.description, style: const TextStyle(color: Color(0xFFC9D3DE), height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          _DifficultyGauge(value: route.difficulty, color: city.accent),
        ],
      ),
    );
  }
}

class _DifficultyGauge extends StatelessWidget {
  const _DifficultyGauge({required this.value, required this.color});

  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: CircularProgressIndicator(
                  value: value / 5,
                  strokeWidth: 8,
                  color: color,
                  backgroundColor: const Color(0xFF263241),
                ),
              ),
              Text('$value/5', style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('zorluk', style: TextStyle(fontSize: 12, color: Color(0xFF91A0AE))),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.route, required this.color});

  final CityRoute route;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _Stat(Icons.payments_rounded, 'Harcama', _money(route.budget)),
      _Stat(Icons.timer_rounded, 'Sure', _duration(route.minutes)),
      _Stat(Icons.route_rounded, 'Mesafe', '${route.distanceKm.toStringAsFixed(1)} km'),
      _Stat(route.pace.icon, 'Tempo', route.pace.label),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 680 ? 2 : 4;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: columns == 2 ? 2.6 : 2.4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (final stat in stats)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xD60F1720),
                  border: Border.all(color: const Color(0xFF263241)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(stat.icon, color: color, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(stat.label, style: const TextStyle(fontSize: 12, color: Color(0xFF91A0AE))),
                          Text(stat.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RoutePicker extends StatelessWidget {
  const _RoutePicker({
    required this.city,
    required this.selectedRoute,
    required this.routes,
    required this.onRouteSelected,
  });

  final TravelCity city;
  final CityRoute selectedRoute;
  final List<CityRoute> routes;
  final ValueChanged<CityRoute> onRouteSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rota secimi', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: routes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = routes[index];
              final selected = item.id == selectedRoute.id;
              return _RouteCard(
                route: item,
                color: city.accent,
                selected: selected,
                onTap: () => onRouteSelected(item),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.route,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final CityRoute route;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withOpacity(0.18) : const Color(0xFF101720),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 248,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? color : const Color(0xFF263241), width: selected ? 1.6 : 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.sports_score_rounded, color: color, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(route.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(route.mood, style: const TextStyle(color: Color(0xFF91A0AE), fontSize: 12)),
              const Spacer(),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _MiniBadge(label: _money(route.budget), color: color),
                  _MiniBadge(label: _duration(route.minutes), color: color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StopList extends StatelessWidget {
  const _StopList({required this.route, required this.color});

  final CityRoute route;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xD60F1720),
        border: Border.all(color: const Color(0xFF263241)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          for (var i = 0; i < route.stops.length; i++)
            _StopTile(
              index: i,
              stop: route.stops[i],
              color: color,
              last: i == route.stops.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StopTile extends StatelessWidget {
  const _StopTile({
    required this.index,
    required this.stop,
    required this.color,
    required this.last,
  });

  final int index;
  final RouteStop stop;
  final Color color;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: last ? Colors.transparent : const Color(0xFF263241))),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withOpacity(0.16),
              border: Border.all(color: color),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${index + 1}', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 12),
          Icon(stop.icon, color: const Color(0xFFC9D3DE), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stop.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(stop.category, style: const TextStyle(color: Color(0xFF91A0AE), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_money(stop.estimatedCost), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('${stop.minutes} dk', style: const TextStyle(color: Color(0xFF91A0AE), fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        border: Border.all(color: color.withOpacity(0.45)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }
}

class _Stat {
  const _Stat(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

String _money(num value) {
  final text = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final reverseIndex = text.length - i;
    buffer.write(text[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write('.');
    }
  }
  return '$buffer TL';
}

String _duration(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours == 0) {
    return '$mins dk';
  }
  if (mins == 0) {
    return '$hours sa';
  }
  return '$hours sa $mins dk';
}
