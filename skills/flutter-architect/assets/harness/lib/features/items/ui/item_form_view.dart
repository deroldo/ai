import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

/// Estado efêmero de widget (controller, validação local) fica na própria view.
class ItemFormView extends StatefulWidget {
  const ItemFormView({
    super.key,
    required this.submitting,
    required this.onSubmit,
    this.error,
    this.titleError,
  });

  final bool submitting;
  final String? error;
  final String? titleError;
  final ValueChanged<String> onSubmit;

  @override
  State<ItemFormView> createState() => _ItemFormViewState();
}

class _ItemFormViewState extends State<ItemFormView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) widget.onSubmit(_title.text);
  }

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Novo item',
    blockExit: widget.submitting,
    children: [
      AppForm(
        formKey: _formKey,
        children: [
          if (widget.error != null) AppBanner(message: widget.error!, tone: AppTone.error),
          AppTextField(
            label: 'Nome',
            controller: _title,
            enabled: !widget.submitting,
            errorText: widget.titleError,
            validator: (v) => (v ?? '').trim().isEmpty ? 'Informe o nome do item' : null,
            onSubmitted: (_) => _submit(),
          ),
          FormActions(
            primary: AppButton(
              label: 'Criar item',
              loadingLabel: 'Criando…',
              loading: widget.submitting,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    ],
  );
}
