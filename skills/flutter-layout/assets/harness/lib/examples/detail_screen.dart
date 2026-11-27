import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';
import 'sample_data.dart';

/// Receita 2: detalhe com ação destrutiva.
class DetailExample extends StatelessWidget {
  const DetailExample({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onReschedule,
    required this.onCancel,
  });

  final RegionState<Booking> state;
  final VoidCallback onRetry;
  final VoidCallback onReschedule;

  /// Lança em caso de falha; o diálogo mostra o erro.
  final Future<void> Function() onCancel;

  Future<void> _cancel(BuildContext context) async {
    final done = await confirmDestructive(
      context,
      title: 'Cancelar agendamento?',
      consequence: 'O horário fica livre para outra pessoa.',
      confirmLabel: 'Cancelar agendamento',
      onConfirm: onCancel,
    );
    if (done && context.mounted) showFeedback(context, 'Agendamento cancelado');
  }

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Agendamento',
    bottomBar: state is! RegionData<Booking>
        ? null
        : BottomActionBar(
            primary: AppButton(label: 'Remarcar', onPressed: onReschedule),
            secondary: AppButton(
              label: 'Cancelar',
              variant: AppButtonVariant.outline,
              expanded: false,
              onPressed: () => _cancel(context),
            ),
          ),
    children: [
      AsyncRegion<Booking>(
        state: state,
        skeleton: Skeletons.detail(),
        onRetry: onRetry,
        builder: (context, b) {
          final status = bookingStatuses[b.status];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.section,
            children: [
              Column(
                spacing: AppSpace.sm,
                children: [
                  AppAvatar(b.professional, size: 72),
                  Text(b.service, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                  if (status != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: StatusChip(status)),
                        StatusHelp(status),
                      ],
                    ),
                ],
              ),
              GroupedList(
                label: 'Quando e com quem',
                children: [
                  AppListItem(title: b.date, leading: const Icon(Icons.event)),
                  AppListItem(title: b.professional, leading: const Icon(Icons.person_outline)),
                ],
              ),
              SummaryBlock(rows: [SummaryRow(b.service, b.price)], total: SummaryRow('Total', b.price)),
            ],
          );
        },
      ),
    ],
  );
}
