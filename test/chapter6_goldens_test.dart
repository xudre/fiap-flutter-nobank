import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/app.dart';
import 'package:nobank_app/app_dependencies.dart';
import 'package:nobank_app/core/storage/cache_store.dart';
import 'package:nobank_app/core/storage/preferences_store.dart';
import 'package:nobank_app/features/banking/data/bank_repository.dart';
import 'package:nobank_app/features/banking/data/memory_bank_api_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final dmSans = FontLoader('DM Sans')
      ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf'));
    final materialIcons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([dmSans.load(), materialIcons.load()]);
  });

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  AppDependencies dependencies(BankRepository repository) {
    return AppDependencies(
      preferences: MemoryPreferencesStore(),
      bankRepository: repository,
      initiallyAuthenticated: true,
      initiallyDark: false,
      initiallyHideBalance: false,
    );
  }

  testWidgets('registra as telas de dados do capítulo 6', (tester) async {
    await setViewport(tester, const Size(390, 844));
    final repository = BankRepository(
      MemoryBankApiDataSource(),
      MemoryCacheStore(),
    );
    await tester.pumpWidget(NoBankApp(dependencies: dependencies(repository)));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chapter6_home.png'),
    );

    await tester.tap(find.text('Extrato'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chapter6_statement.png'),
    );

    await tester.tap(find.text('Salário'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chapter6_transaction_detail.png'),
    );
  });

  testWidgets('registra a Home com cache offline', (tester) async {
    await setViewport(tester, const Size(390, 844));
    final api = MemoryBankApiDataSource();
    final repository = BankRepository(api, MemoryCacheStore());
    await repository.loadSnapshot();
    api.offline = true;

    await tester.pumpWidget(NoBankApp(dependencies: dependencies(repository)));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chapter6_home_offline.png'),
    );
  });

  testWidgets('registra o comprovante consultado pelo ID', (tester) async {
    await setViewport(tester, const Size(430, 1100));
    final repository = BankRepository(
      MemoryBankApiDataSource(clock: () => DateTime.utc(2026, 9, 11, 22, 9)),
      MemoryCacheStore(),
    );
    await tester.pumpWidget(NoBankApp(dependencies: dependencies(repository)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pix'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pix-amount')), '15000');
    await tester.enterText(find.byKey(const Key('pix-key')), 'joao@pix.com');
    await tester.tap(find.byKey(const Key('pix-continue')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chapter6_pix_review.png'),
    );
    await tester.tap(find.byKey(const Key('pix-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver comprovante'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chapter6_receipt.png'),
    );
  });
}
