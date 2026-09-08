import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/app.dart';

void main() {
  Future<void> setViewport(WidgetTester tester, {required Size size}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  testWidgets('usa navegação lateral em uma janela larga', (tester) async {
    await setViewport(tester, size: const Size(1200, 900));
    await tester.pumpWidget(const NoBankApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Boa tarde, Marina'), findsOneWidget);
  });

  testWidgets('usa navegação inferior e permite ocultar o saldo', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 900));
    await tester.pumpWidget(const NoBankApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('R\$ 6.532,17'), findsOneWidget);

    await tester.tap(find.byTooltip('Ocultar saldo'));
    await tester.pump();

    expect(find.text('R\$ ••••••'), findsOneWidget);
    expect(find.byTooltip('Exibir saldo'), findsOneWidget);
  });

  testWidgets('abre o extrato pela ação da página inicial', (tester) async {
    await setViewport(tester, size: const Size(430, 900));
    await tester.pumpWidget(const NoBankApp());

    await tester.tap(find.text('Ver extrato'));
    await tester.pump();

    expect(find.text('Conta de internet'), findsOneWidget);
    expect(find.text('Farmácia Central'), findsOneWidget);
  });

  testWidgets('atende às diretrizes automatizadas de acessibilidade', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 900));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const NoBankApp());

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('mantém a Home utilizável com texto ampliado', (tester) async {
    await setViewport(tester, size: const Size(430, 1200));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const NoBankApp());

    expect(find.text('Boa tarde, Marina'), findsOneWidget);
    expect(find.text('Cartões'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
