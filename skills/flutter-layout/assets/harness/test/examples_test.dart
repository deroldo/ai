import 'package:flutter_test/flutter_test.dart';
import 'package:kit_harness/examples/admin_screen.dart';
import 'package:kit_harness/examples/detail_screen.dart';
import 'package:kit_harness/examples/flow_screens.dart';
import 'package:kit_harness/examples/form_screen.dart';
import 'package:kit_harness/examples/gate_screens.dart';
import 'package:kit_harness/examples/home_screens.dart';
import 'package:kit_harness/examples/list_screen.dart';
import 'package:kit_harness/examples/sample_data.dart';
import 'package:kit_harness/examples/settings_screen.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void nothing() {}
void ignore(Object? _) {}
Future<void> done() async {}

Widget list(RegionState<List<Booking>> state, [BookingView view = BookingView.upcoming]) => ListExample(
  state: state,
  view: view,
  onView: ignore,
  onRetry: nothing,
  onRefresh: done,
  onOpen: ignore,
  onCreate: nothing,
);

Widget detail(RegionState<Booking> state) =>
    DetailExample(state: state, onRetry: nothing, onReschedule: nothing, onCancel: done);

Widget admin(RegionState<List<Customer>> state, [String query = '']) => AdminExample(
  state: state,
  query: query,
  onQuery: ignore,
  onClearQuery: nothing,
  onRetry: nothing,
  onNav: ignore,
  onSave: nothing,
);

Widget consumer(Booking? next, RegionState<List<Booking>> recent) =>
    ConsumerHomeExample(next: next, recent: recent, onRetry: nothing, onOpen: ignore, onNav: ignore);

Widget ops(RegionState<DayMetrics> m) => OpsHomeExample(metrics: m, onRetry: nothing, onAction: ignore);

final screens = <String, Widget Function()>{
  'lista carregando': () => list(const RegionLoading()),
  'lista erro': () => list(const RegionError('Confira a internet e tente de novo.')),
  'lista vazia': () => list(const RegionData([])),
  'lista conteúdo': () => list(const RegionData(sampleBookings)),
  'detalhe carregando': () => detail(const RegionLoading()),
  'detalhe conteúdo': () => detail(RegionData(sampleBookings.first)),
  'formulário': () => FormExample(onSubmit: (_, _, _) async => null),
  'etapa': () => const StepExample(selected: 'Bruno Lima', onSelect: ignore, onContinue: nothing),
  'resumo enviando': () => const SummaryExample(sending: true, onConfirm: nothing, onChange: nothing),
  'resumo': () => const SummaryExample(sending: false, onConfirm: nothing, onChange: nothing),
  'home consumo': () => consumer(sampleBookings.first, const RegionData(sampleBookings)),
  'home consumo carregando': () => consumer(null, const RegionLoading()),
  'home operacional': () => ops(const RegionData(DayMetrics('128', 'R\$ 12.480,00'))),
  'home operacional erro': () => ops(const RegionError('Não foi possível carregar.')),
  'perfil': () => SettingsExample(
    reminders: true,
    onReminders: ignore,
    onEdit: nothing,
    onSignOut: nothing,
    onDelete: done,
  ),
  'admin carregando': () => admin(const RegionLoading()),
  'admin erro': () => admin(const RegionError('Não foi possível carregar.')),
  'admin vazio': () => admin(const RegionData([])),
  'admin busca vazia': () => admin(const RegionData([]), 'zzz'),
  'admin conteúdo': () => admin(const RegionData(sampleCustomers)),
  'atualização': () => const UpdateRequiredExample(onUpdate: nothing),
  'onboarding': () => const OnboardingExample(onDone: nothing),
  'login': () => const LoginExample(
    sending: false,
    error: 'E-mail ou senha incorretos.',
    onSubmit: nothing,
    onForgot: nothing,
  ),
};

void main() {
  const sizes = [Size(360, 800), Size(800, 900), Size(1280, 800)];
  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name não estoura em nenhum tamanho, tema ou escala', (tester) async {
      for (final size in sizes) {
        for (final brightness in Brightness.values) {
          for (final scale in [1.0, 2.0]) {
            await tester.pumpWidget(const SizedBox());
            await pumpApp(tester, build(), size: size, brightness: brightness, textScale: scale);
            expect(tester.takeException(), isNull, reason: '$size ${brightness.name} ${scale}x');
          }
        }
      }
    });
  }

  testWidgets('erro nunca aparece como vazio', (tester) async {
    await pumpApp(tester, list(const RegionError('Sem conexão.')));
    expect(find.text('Sem conexão.'), findsOneWidget);
    expect(find.text('Você ainda não tem agendamentos'), findsNothing);
    expect(find.text('Tentar de novo'), findsOneWidget);
  });

  testWidgets('cada aba tem o próprio vazio', (tester) async {
    await pumpApp(tester, list(const RegionData([]), BookingView.past));
    expect(find.text('Nenhum agendamento anterior'), findsOneWidget);
    expect(find.text('Agendar horário'), findsNothing);
  });

  testWidgets('admin: vazio de busca difere do vazio inicial', (tester) async {
    await pumpApp(tester, admin(const RegionData([]), 'zzz'), size: const Size(1280, 800));
    expect(find.text('Limpar busca'), findsOneWidget);
    expect(find.text('Cadastrar cliente'), findsNothing);
  });

  testWidgets('menu lateral é fixo em tela larga e drawer abaixo de 1024', (tester) async {
    await pumpApp(tester, admin(const RegionData(sampleCustomers)), size: const Size(1280, 800));
    expect(find.text('Configurações'), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, admin(const RegionData(sampleCustomers)), size: const Size(800, 900));
    expect(find.text('Configurações'), findsNothing);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await settle(tester);
    expect(find.text('Configurações'), findsOneWidget);
  });

  testWidgets('painel lateral abre e fecha com Esc, inclusive em tela estreita', (tester) async {
    for (final size in [const Size(1280, 800), const Size(360, 800)]) {
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, admin(const RegionData(sampleCustomers)), size: size);
      await tester.tap(find.text('Novo cliente').first);
      await settle(tester);
      expect(find.text('Salvar cliente'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(find.text('Salvar cliente'), findsNothing);
    }
  });

  testWidgets('formulário: erro do servidor vai para o campo e some ao editar', (tester) async {
    await pumpApp(
      tester,
      FormExample(
        onSubmit: (_, _, _) async => const SubmitFailure(
          message: 'Revise os campos destacados.',
          fields: {'email': 'Este e-mail já tem conta'},
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ana');
    await tester.enterText(fields.at(1), 'ana@example.com');
    await tester.enterText(fields.at(2), 'segredo-longo');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await settle(tester);
    expect(find.text('Este e-mail já tem conta'), findsOneWidget);
    expect(find.text('Revise os campos destacados.'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget, reason: 'erro não limpa o formulário');

    await tester.enterText(fields.at(1), 'outra@example.com');
    await settle(tester);
    expect(find.text('Este e-mail já tem conta'), findsNothing);
  });
}
