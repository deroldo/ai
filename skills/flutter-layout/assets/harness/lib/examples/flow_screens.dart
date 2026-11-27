import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

/// Receita 4: uma decisão por etapa; "Continuar" só depois de escolher.
class StepExample extends StatelessWidget {
  const StepExample({super.key, required this.selected, required this.onSelect, required this.onContinue});

  final String? selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onContinue;

  static const _people = ['Marina Albuquerque', 'Bruno Lima', 'Carla Dias'];

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Agendar',
    bottomBar: BottomActionBar(
      caption: selected == null ? null : 'Com $selected',
      primary: AppButton(label: 'Continuar', onPressed: selected == null ? null : onContinue),
    ),
    children: [
      const StepProgress(current: 2, total: 3, label: 'Profissional'),
      Text('Com quem você quer agendar?', style: Theme.of(context).textTheme.headlineSmall),
      Column(
        spacing: AppSpace.md,
        children: [
          for (final name in _people)
            AppCard(selected: name == selected, onTap: () => onSelect(name), child: IdentityCell(name)),
        ],
      ),
    ],
  );
}

/// Receita 5: resumo antes de confirmar. Valores vêm do servidor.
class SummaryExample extends StatelessWidget {
  const SummaryExample({super.key, required this.sending, required this.onConfirm, required this.onChange});

  final bool sending;
  final VoidCallback onConfirm;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Revisar e confirmar',
    blockExit: sending,
    bottomBar: BottomActionBar(
      caption: 'Total R\$ 45,00',
      primary: AppButton(
        label: 'Confirmar agendamento',
        loadingLabel: 'Confirmando…',
        loading: sending,
        onPressed: onConfirm,
      ),
    ),
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.sm,
          children: [
            Text('Manicure', style: Theme.of(context).textTheme.titleMedium),
            const MetaRow(Icons.person_outline, 'Bruno Lima'),
            const MetaRow(Icons.event, 'Sáb, 28 nov · 09:30'),
            AppButton(
              label: 'Alterar',
              onPressed: sending ? null : onChange,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.small,
              expanded: false,
            ),
          ],
        ),
      ),
      const SummaryBlock(
        rows: [SummaryRow('Manicure', 'R\$ 45,00')],
        total: SummaryRow('Total', 'R\$ 45,00'),
      ),
      const AppBanner(message: 'Cancelamento sem custo até 24 horas antes.'),
    ],
  );
}
