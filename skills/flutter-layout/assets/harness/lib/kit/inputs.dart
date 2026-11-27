import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Campo do kit. O visual vem do tema; o erro do servidor entra por
/// [errorText] e a ajuda some enquanto houver erro.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.icon,
    this.help,
    this.errorText,
    this.optional = false,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.obscure = false,
    this.suffix,
  });

  final String label;
  final TextEditingController? controller;
  final IconData? icon;
  final String? help;
  final String? errorText;
  final bool optional;
  final bool enabled;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscure;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    enabled: enabled,
    maxLines: maxLines,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    inputFormatters: inputFormatters,
    validator: validator,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    obscureText: obscure,
    decoration: InputDecoration(
      labelText: optional ? '$label (opcional)' : label,
      helperText: errorText == null ? help : null,
      errorText: errorText,
      prefixIcon: icon == null ? null : Icon(icon, size: AppSize.iconSm),
      suffixIcon: suffix,
    ),
  );
}

/// Senha com mostrar/ocultar e regra visível.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.label = 'Senha',
    this.controller,
    this.help,
    this.errorText,
    this.enabled = true,
    this.validator,
    this.onSubmitted,
    this.autofillHints = const [AutofillHints.password],
  });

  final String label;
  final TextEditingController? controller;
  final String? help;
  final String? errorText;
  final bool enabled;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String> autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: widget.label,
    controller: widget.controller,
    help: widget.help,
    errorText: widget.errorText,
    enabled: widget.enabled,
    validator: widget.validator,
    onSubmitted: widget.onSubmitted,
    autofillHints: widget.autofillHints,
    icon: Icons.lock_outline,
    obscure: _hidden,
    suffix: IconButton(
      tooltip: _hidden ? 'Mostrar senha' : 'Ocultar senha',
      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _hidden = !_hidden),
    ),
  );
}

class AppOption<T> {
  const AppOption(this.value, this.label, {this.count});
  final T value;
  final String label;

  /// Só contagem real vinda do servidor.
  final int? count;

  String get text => count == null ? label : '$label ($count)';
}

/// Filtro em chips (2 a 6 opções), com rolagem horizontal.
class FilterChips<T> extends StatelessWidget {
  const FilterChips({super.key, required this.options, required this.selected, required this.onSelected});

  final List<AppOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: AppSpace.sm,
      children: [
        for (final o in options)
          FilterChip(
            label: Text(o.text),
            selected: o.value == selected,
            onSelected: (_) => onSelected(o.value),
          ),
      ],
    ),
  );
}

/// Abas de visão da mesma lista (não é filtro): cada uma tem o próprio vazio.
class ViewTabs<T> extends StatelessWidget {
  const ViewTabs({super.key, required this.options, required this.selected, required this.onSelected});

  final List<AppOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: s.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final o in options)
              Semantics(
                selected: o.value == selected,
                child: InkWell(
                  onTap: () => onSelected(o.value),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppSize.target),
                    padding: const EdgeInsets.all(AppSpace.md),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2,
                          color: o.value == selected ? s.primary : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      o.text,
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: o.value == selected ? s.onSurface : s.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total, required this.label});

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.sm,
      children: [
        Text(
          'Etapa $current de $total · $label',
          style: theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        LinearProgressIndicator(
          value: current / total,
          minHeight: AppSpace.xs,
          borderRadius: AppRadius.brPill,
          backgroundColor: theme.colorScheme.surfaceContainerHigh,
        ),
      ],
    );
  }
}

/// Fim do formulário: respiro de 32, primária e secundária opcional. Fica no
/// corpo (uma barra fixa ficaria atrás do teclado).
class FormActions extends StatelessWidget {
  const FormActions({super.key, required this.primary, this.secondary});
  final Widget primary;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.beforeSubmit - AppSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.sm,
      children: [primary, ?secondary],
    ),
  );
}

/// Formulário com campos a 16 e Enter/Tab em ordem visual.
class AppForm extends StatelessWidget {
  const AppForm({super.key, this.formKey, required this.children});
  final GlobalKey<FormState>? formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: AutofillGroup(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.lg, children: children),
    ),
  );
}
