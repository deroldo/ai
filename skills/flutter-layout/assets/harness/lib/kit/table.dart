import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'surfaces.dart';
import 'tokens.dart';

class TableColumnSpec {
  const TableColumnSpec(this.label, {this.flex = 1, this.numeric = false});
  final String label;
  final int flex;

  /// Número e dinheiro alinham à direita.
  final bool numeric;
}

class TableRowSpec {
  const TableRowSpec({required this.cells, this.onTap});
  final List<Widget> cells;
  final VoidCallback? onTap;
}

/// Um cartão, cabeçalho em eyebrow e linhas com divisor. Com largura menor
/// que [minWidth], rola na horizontal. [placeholder] ocupa o corpo para
/// loading, vazio e erro. Pagine no servidor: as linhas não são virtualizadas.
class AppDataTable extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.placeholder,
    this.minWidth = AppSize.tableMinWidth,
  });

  final List<TableColumnSpec> columns;
  final List<TableRowSpec> rows;
  final Widget? placeholder;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.max(constraints.maxWidth, minWidth);
          return Column(
            children: [
              _ScrollX(
                width: width,
                header: Column(
                  children: [
                    Container(
                      color: s.surfaceContainerLow,
                      child: _line([for (final c in columns) Eyebrow(c.label)]),
                    ),
                    if (placeholder == null)
                      for (final row in rows) ...[
                        const Divider(),
                        InkWell(onTap: row.onTap, child: _line(row.cells)),
                      ],
                  ],
                ),
              ),
              if (placeholder != null) ...[
                const Divider(),
                Padding(padding: const EdgeInsets.all(AppSpace.lg), child: placeholder),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _line(List<Widget> cells) {
    assert(cells.length == columns.length, 'uma célula por coluna');
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.target),
      child: Row(
        children: [
          for (final (i, cell) in cells.indexed)
            Expanded(
              flex: columns[i].flex,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
                child: Align(
                  alignment: columns[i].numeric ? Alignment.centerRight : Alignment.centerLeft,
                  child: cell,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScrollX extends StatefulWidget {
  const _ScrollX({required this.width, required this.header});
  final double width;
  final Widget header;

  @override
  State<_ScrollX> createState() => _ScrollXState();
}

class _ScrollXState extends State<_ScrollX> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controller,
    child: SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: SizedBox(width: widget.width, child: widget.header),
    ),
  );
}

/// Busca flexível + filtros + ações, quebrando linha quando estreito.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.search, this.trailing = const []});
  final Widget search;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(width: math.min(c.maxWidth, 360), child: search),
        ...trailing,
      ],
    ),
  );
}

class Pagination extends StatelessWidget {
  const Pagination({super.key, required this.label, this.onPrevious, this.onNext});

  /// "Página 2", ou "21–40 de 134" só com total real do servidor.
  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpace.sm,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      for (final (text, action) in [('Anterior', onPrevious), ('Próxima', onNext)])
        AppButton(
          label: text,
          onPressed: action,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.small,
          expanded: false,
        ),
    ],
  );
}
