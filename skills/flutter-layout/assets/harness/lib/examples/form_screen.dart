import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

/// Resposta de envio já traduzida pela camada de dados.
class SubmitFailure {
  const SubmitFailure({this.message, this.fields = const {}});
  final String? message;
  final Map<String, String> fields;
}

/// Receita 3: formulário. Os controllers vivem no State, o erro do servidor
/// volta para cada campo e a saída fica bloqueada durante o envio.
class FormExample extends StatefulWidget {
  const FormExample({super.key, required this.onSubmit});

  /// `null` = sucesso.
  final Future<SubmitFailure?> Function(String name, String email, String password) onSubmit;

  @override
  State<FormExample> createState() => _FormExampleState();
}

class _FormExampleState extends State<FormExample> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _sending = false;
  SubmitFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final failure = await widget.onSubmit(_name.text.trim(), _email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _failure = failure;
    });
    if (failure == null) showFeedback(context, 'Conta criada');
  }

  /// Editar o campo limpa o erro que o servidor apontou nele.
  void _clear(String field) {
    final failure = _failure;
    if (failure == null || !failure.fields.containsKey(field)) return;
    setState(
      () => _failure = SubmitFailure(message: failure.message, fields: Map.of(failure.fields)..remove(field)),
    );
  }

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Criar conta',
    blockExit: _sending,
    children: [
      AppForm(
        formKey: _formKey,
        children: [
          if (_failure?.message != null) AppBanner(message: _failure!.message!, tone: AppTone.error),
          AppTextField(
            label: 'Nome',
            controller: _name,
            enabled: !_sending,
            icon: Icons.person_outline,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            errorText: _failure?.fields['name'],
            onChanged: (_) => _clear('name'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Informe seu nome' : null,
          ),
          AppTextField(
            label: 'E-mail',
            controller: _email,
            enabled: !_sending,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            errorText: _failure?.fields['email'],
            onChanged: (_) => _clear('email'),
            validator: (v) => (v ?? '').contains('@') ? null : 'Informe um e-mail com @',
          ),
          PasswordField(
            controller: _password,
            enabled: !_sending,
            help: 'Pelo menos 8 caracteres',
            errorText: _failure?.fields['password'],
            autofillHints: const [AutofillHints.newPassword],
            validator: (v) => (v ?? '').length < 8 ? 'Use pelo menos 8 caracteres' : null,
            onSubmitted: (_) => _submit(),
          ),
          FormActions(
            primary: AppButton(
              label: 'Criar conta',
              loadingLabel: 'Criando…',
              loading: _sending,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    ],
  );
}
