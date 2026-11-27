import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

class Customer {
  const Customer(this.name, this.phone, this.lastVisit, this.spent);
  final String name, phone, lastVisit, spent;
}

const sampleCustomers = [
  Customer('Marina Albuquerque de Vasconcelos', '(81) 90000-0001', '20/11/2026', 'R\$ 12.480,00'),
  Customer('Bruno Lima', '(81) 90000-0002', '18/11/2026', 'R\$ 320,00'),
];

const _columns = [
  TableColumnSpec('Cliente', flex: 3),
  TableColumnSpec('Última visita', flex: 2),
  TableColumnSpec('Total gasto', flex: 2, numeric: true),
];

/// Receita 9: listagem em tela larga, com busca, tabela e painel lateral.
class AdminExample extends StatelessWidget {
  const AdminExample({
    super.key,
    required this.state,
    required this.query,
    required this.onQuery,
    required this.onClearQuery,
    required this.onRetry,
    required this.onNav,
    required this.onSave,
  });

  final RegionState<List<Customer>> state;
  final String query;
  final ValueChanged<String> onQuery;
  final VoidCallback onClearQuery;
  final VoidCallback onRetry;
  final ValueChanged<String> onNav;
  final VoidCallback onSave;

  void _openPanel(BuildContext context) => showSidePanel<void>(
    context,
    builder: (context) => SidePanel(
      title: 'Novo cliente',
      primary: AppButton(label: 'Salvar cliente', onPressed: onSave, expanded: false),
      secondary: AppButton(
        label: 'Voltar',
        variant: AppButtonVariant.ghost,
        expanded: false,
        onPressed: () => Navigator.pop(context),
      ),
      child: const AppForm(
        children: [
          AppTextField(label: 'Nome'),
          AppTextField(label: 'Telefone'),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = state;
    final rows = s is RegionData<List<Customer>> ? s.data : const <Customer>[];
    final Widget? placeholder = switch (s) {
      RegionLoading() => Skeletons.tiles(5),
      RegionError(:final message) => StateView.error(message: message, onRetry: onRetry),
      RegionData() when rows.isNotEmpty => null,
      RegionData() when query.isNotEmpty => StateView(
        kind: StateKind.emptyFiltered,
        title: 'Nenhum cliente para "$query"',
        actionLabel: 'Limpar busca',
        onAction: onClearQuery,
      ),
      RegionData() => StateView(
        kind: StateKind.empty,
        title: 'Nenhum cliente cadastrado',
        actionLabel: 'Cadastrar cliente',
        onAction: () => _openPanel(context),
      ),
    };

    return WideScreen(
      brand: 'Studio Aurora',
      groups: const [
        NavGroup('Operação', [
          NavEntry('agenda', Icons.event_outlined, 'Agenda'),
          NavEntry('customers', Icons.people_outline, 'Clientes'),
        ]),
        NavGroup('Conta', [NavEntry('settings', Icons.settings_outlined, 'Configurações')]),
      ],
      currentId: 'customers',
      onSelect: onNav,
      footer: const Text('Ana Souza · Gestão'),
      header: PageHeader(
        'Clientes',
        description: 'Quem já foi atendido no estabelecimento.',
        primary: AppButton(
          label: 'Novo cliente',
          icon: Icons.add,
          size: AppButtonSize.medium,
          expanded: false,
          onPressed: () => _openPanel(context),
        ),
      ),
      children: [
        FilterBar(
          search: AppTextField(label: 'Buscar por nome ou telefone', icon: Icons.search, onChanged: onQuery),
        ),
        AppDataTable(
          columns: _columns,
          placeholder: placeholder,
          rows: [
            for (final c in rows)
              TableRowSpec(
                onTap: () => _openPanel(context),
                cells: [
                  IdentityCell(c.name, subtitle: c.phone),
                  Text(c.lastVisit, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(c.spent, textAlign: TextAlign.end, style: Theme.of(context).textTheme.money),
                ],
              ),
          ],
        ),
        if (rows.isNotEmpty) const Pagination(label: 'Página 1'),
      ],
    );
  }
}
