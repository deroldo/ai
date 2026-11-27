import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

/// Receita 8: perfil e configurações com listas agrupadas.
class SettingsExample extends StatelessWidget {
  const SettingsExample({
    super.key,
    required this.reminders,
    required this.onReminders,
    required this.onEdit,
    required this.onSignOut,
    required this.onDelete,
  });

  final bool reminders;
  final ValueChanged<bool> onReminders;
  final VoidCallback onEdit;
  final VoidCallback onSignOut;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Perfil',
    children: [
      AppCard(
        onTap: onEdit,
        child: const Row(
          children: [
            Expanded(child: IdentityCell('Ana Souza', subtitle: 'ana@example.com')),
            Icon(Icons.chevron_right),
          ],
        ),
      ),
      GroupedList(
        label: 'Preferências',
        children: [SwitchListTile(title: const Text('Lembretes'), value: reminders, onChanged: onReminders)],
      ),
      GroupedList(
        label: 'Conta',
        children: [
          AppListItem(title: 'Sair', leading: const Icon(Icons.logout), destructive: true, onTap: onSignOut),
          AppListItem(
            title: 'Excluir conta',
            leading: const Icon(Icons.delete_outline),
            destructive: true,
            onTap: () => confirmDestructive(
              context,
              title: 'Excluir conta?',
              consequence: 'Seus dados são apagados e não há como desfazer.',
              confirmLabel: 'Excluir conta',
              onConfirm: onDelete,
            ),
          ),
        ],
      ),
    ],
  );
}
