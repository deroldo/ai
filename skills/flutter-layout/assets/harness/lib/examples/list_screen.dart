import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';
import 'sample_data.dart';

enum BookingView { upcoming, past }

/// Receita 1: lista com abas de visão e os 4 estados.
class ListExample extends StatelessWidget {
  const ListExample({
    super.key,
    required this.state,
    required this.view,
    required this.onView,
    required this.onRetry,
    required this.onRefresh,
    required this.onOpen,
    required this.onCreate,
    this.onEndReached,
  });

  final RegionState<List<Booking>> state;
  final BookingView view;
  final ValueChanged<BookingView> onView;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final ValueChanged<Booking> onOpen;
  final VoidCallback onCreate;
  final VoidCallback? onEndReached;

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Meus agendamentos',
    onRefresh: onRefresh,
    onEndReached: onEndReached,
    children: [
      ViewTabs(
        options: const [
          AppOption(BookingView.upcoming, 'Próximos'),
          AppOption(BookingView.past, 'Anteriores'),
        ],
        selected: view,
        onSelected: onView,
      ),
      AsyncRegion<List<Booking>>(
        state: state,
        skeleton: Skeletons.cards(),
        onRetry: onRetry,
        isEmpty: (items) => items.isEmpty,
        empty: view == BookingView.upcoming
            ? StateView(
                kind: StateKind.empty,
                title: 'Você ainda não tem agendamentos',
                actionLabel: 'Agendar horário',
                onAction: onCreate,
              )
            : const StateView(
                kind: StateKind.empty,
                title: 'Nenhum agendamento anterior',
                message: 'Os concluídos e cancelados ficam aqui.',
              ),
        builder: (context, items) => Column(
          spacing: AppSpace.md,
          children: [for (final b in items) BookingCard(b, onTap: () => onOpen(b))],
        ),
      ),
    ],
  );
}

class BookingCard extends StatelessWidget {
  const BookingCard(this.booking, {super.key, required this.onTap});
  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = bookingStatuses[booking.status];
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.md,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.md,
            children: [
              const IconAvatar(Icons.content_cut),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.service,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      'com ${booking.professional}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Wrap: com texto grande, chip e valor descem em vez de estourar.
          if (status != null) Align(alignment: Alignment.centerLeft, child: StatusChip(status)),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpace.md,
            children: [
              MetaRow(Icons.event, booking.date),
              Text(booking.price, style: theme.textTheme.money),
            ],
          ),
        ],
      ),
    );
  }
}
