import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  layoutTests();
  testWidgets('botão em loading não dispara de novo', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      Scaffold(
        body: AppButton(label: 'Salvar', loading: true, onPressed: () => taps++),
      ),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
  });

  testWidgets('AsyncRegion mostra um estado por vez', (tester) async {
    Widget region(RegionState<List<int>> state) => Scaffold(
      body: AsyncRegion<List<int>>(
        state: state,
        skeleton: const Text('skeleton'),
        onRetry: () {},
        isEmpty: (d) => d.isEmpty,
        empty: const Text('vazio'),
        builder: (_, d) => const Text('conteúdo'),
      ),
    );
    final cases = <RegionState<List<int>>, String>{
      const RegionLoading(): 'skeleton',
      const RegionError('falhou'): 'falhou',
      const RegionData([]): 'vazio',
      const RegionData([1]): 'conteúdo',
    };
    for (final MapEntry(key: state, value: visible) in cases.entries) {
      await pumpApp(tester, region(state));
      for (final text in cases.values) {
        expect(find.text(text), text == visible ? findsOneWidget : findsNothing, reason: '$visible: $text');
      }
    }
  });

  testWidgets('confirmação destrutiva: trava durante o envio e mostra o erro dentro', (tester) async {
    var calls = 0;
    var gate = Completer<void>();
    bool? result;
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await confirmDestructive(
              context,
              title: 'Excluir item?',
              consequence: 'Não há como desfazer.',
              confirmLabel: 'Excluir item',
              onConfirm: () {
                calls++;
                return gate.future;
              },
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await settle(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(calls, 1);
    expect(find.text('Excluir item?'), findsOneWidget);

    final reported = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    gate.completeError(Exception('falha'));
    await settle(tester);
    FlutterError.onError = previous;
    expect(reported, hasLength(1));
    expect(find.text('Não foi possível concluir. Tente de novo.'), findsOneWidget);

    gate = Completer<void>();
    await tester.tap(find.byType(FilledButton));
    gate.complete();
    await settle(tester);
    expect(find.text('Excluir item?'), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('blockExit impede voltar durante o envio', (tester) async {
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AppScreen(title: 'envio', blockExit: true, children: []),
              ),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('envio'), findsOneWidget);
  });

  testWidgets('navegação flutuante: rótulos acessíveis, alvos e toque na aba atual', (tester) async {
    final handle = tester.ensureSemantics();
    final taps = <int>[];
    await pumpApp(
      tester,
      Scaffold(
        bottomNavigationBar: FloatingNav(
          destinations: const [
            AppDestination(Icons.home_outlined, Icons.home, 'Início'),
            AppDestination(Icons.person_outline, Icons.person, 'Perfil'),
          ],
          currentIndex: 0,
          onSelect: taps.add,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byIcon(Icons.home));
    expect(taps, [0]);
    handle.dispose();
  });

  testWidgets('skeleton fica estático com movimento reduzido', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(data: MediaQueryData(disableAnimations: true), child: SkeletonBox(width: 40)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('cartão selecionado mostra o check', (tester) async {
    await pumpApp(tester, const Scaffold(body: AppCard(selected: true, child: Text('a'))));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  test('avatar: iniciais e tom estável', () {
    expect(AppAvatar.initials('Ana Maria Souza'), 'AS');
    expect(AppAvatar.initials('  '), '?');
    expect(AppAvatar.toneFor('Ana Souza'), AppAvatar.toneFor('Ana Souza'));
  });
}

void layoutTests() {
  testWidgets('resumo: valor encostado à direita', (tester) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: SummaryBlock(
          rows: [SummaryRow('Um rótulo longo o bastante para quebrar em várias linhas', 'R\$ 1,00')],
        ),
      ),
    );
    expect(tester.getTopRight(find.text('R\$ 1,00')).dx, 360);
  });

  testWidgets('barra inferior: a primária ocupa o resto da largura', (tester) async {
    await pumpApp(
      tester,
      Scaffold(
        bottomNavigationBar: BottomActionBar(
          primary: AppButton(label: 'Remarcar', onPressed: () {}),
          secondary: AppButton(
            label: 'Cancelar',
            onPressed: () {},
            variant: AppButtonVariant.outline,
            expanded: false,
          ),
        ),
      ),
    );
    expect(tester.getTopRight(find.byType(FilledButton)).dx, 360 - AppSpace.lg);
  });

  testWidgets('indicador: rótulo usa a largura inteira do cartão', (tester) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: SizedBox(
          width: 190,
          child: StatCard(label: 'Agendamentos', value: '1', icon: Icons.event),
        ),
      ),
    );
    expect(tester.getSize(find.text('AGENDAMENTOS')).height, lessThan(20));
  });
}
