import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';
import 'sample_data.dart';

const homeDestinations = [
  AppDestination(Icons.home_outlined, Icons.home, 'Início'),
  AppDestination(Icons.event_outlined, Icons.event, 'Agenda'),
  AppDestination(Icons.person_outline, Icons.person, 'Perfil'),
];

/// Receita 6: home de consumo. Um herói só quando há algo pedindo atenção.
class ConsumerHomeExample extends StatelessWidget {
  const ConsumerHomeExample({
    super.key,
    required this.next,
    required this.recent,
    required this.onRetry,
    required this.onOpen,
    required this.onNav,
  });

  final Booking? next;
  final RegionState<List<Booking>> recent;
  final VoidCallback onRetry;
  final ValueChanged<Booking> onOpen;
  final ValueChanged<int> onNav;

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Início',
    bottomBar: FloatingNav(destinations: homeDestinations, currentIndex: 0, onSelect: onNav),
    children: [
      Text('Olá, Ana', style: Theme.of(context).textTheme.titleLarge),
      if (next case final booking?)
        HeroCard(
          eyebrow: 'Próximo horário',
          title: booking.date,
          body: booking.service,
          actionLabel: 'Ver detalhes',
          onAction: () => onOpen(booking),
        ),
      AppSection(
        header: const SectionHeader('Recentes'),
        children: [
          AsyncRegion<List<Booking>>(
            state: recent,
            skeleton: Skeletons.tiles(2),
            onRetry: onRetry,
            compact: true,
            isEmpty: (items) => items.isEmpty,
            empty: const CompactState(message: 'Seus atendimentos aparecem aqui.'),
            builder: (context, items) => GroupedList(
              children: [
                for (final b in items)
                  AppListItem(
                    title: b.service,
                    subtitle: b.date,
                    leading: const IconAvatar(Icons.history),
                    onTap: () => onOpen(b),
                  ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

class DayMetrics {
  const DayMetrics(this.bookings, this.revenue);
  final String bookings, revenue;
}

/// Receita 7: home operacional, densa e sem decoração.
class OpsHomeExample extends StatelessWidget {
  const OpsHomeExample({super.key, required this.metrics, required this.onRetry, required this.onAction});

  final RegionState<DayMetrics> metrics;
  final VoidCallback onRetry;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Início',
    children: [
      Text('Studio Aurora · hoje', style: Theme.of(context).textTheme.titleLarge),
      AsyncRegion<DayMetrics>(
        state: metrics,
        skeleton: const Row(
          spacing: AppSpace.md,
          children: [
            Expanded(child: SkeletonBox(height: 120, radius: AppRadius.card)),
            Expanded(child: SkeletonBox(height: 120, radius: AppRadius.card)),
          ],
        ),
        onRetry: onRetry,
        compact: true,
        builder: (context, m) => AppGrid(
          children: [
            StatCard(label: 'Agendamentos', value: m.bookings, icon: Icons.event),
            StatCard(
              label: 'Receita do dia',
              value: m.revenue,
              icon: Icons.payments_outlined,
              delta: const MetricDelta('8%', positive: true, period: 'vs. ontem'),
            ),
          ],
        ),
      ),
      AppSection(
        header: const SectionHeader('Ações rápidas'),
        children: [
          AppGrid(
            minItemWidth: 96,
            children: [
              for (final (icon, label) in const [
                (Icons.add, 'Novo horário'),
                (Icons.person_add_alt, 'Novo cliente'),
                (Icons.block, 'Bloquear agenda'),
              ])
                QuickAction(icon: icon, label: label, onTap: () => onAction(label)),
            ],
          ),
        ],
      ),
    ],
  );
}
