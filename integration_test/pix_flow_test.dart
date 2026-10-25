import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nobank_app/app.dart';
import 'package:nobank_app/app_dependencies.dart';
import 'package:nobank_app/core/storage/cache_store.dart';
import 'package:nobank_app/core/storage/preferences_store.dart';
import 'package:nobank_app/features/banking/data/bank_repository.dart';
import 'package:nobank_app/features/banking/data/bank_api_data_source.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('login, Pix e comprovante no navegador', (tester) async {
    const useHttp = bool.fromEnvironment('HTTP_INTEGRATION');
    final dependencies = useHttp
        ? AppDependencies(
            preferences: MemoryPreferencesStore(),
            bankRepository: BankRepository(
              DioBankApiDataSource(),
              MemoryCacheStore(),
            ),
            initiallyAuthenticated: false,
            initiallyDark: false,
            initiallyHideBalance: false,
          )
        : AppDependencies.memory();
    await tester.pumpWidget(NoBankApp(dependencies: dependencies));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pix'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pix-amount')), '15000');
    await tester.enterText(find.byKey(const Key('pix-key')), 'joao@pix.com');
    await tester.tap(find.byKey(const Key('pix-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pix-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Pix enviado!'), findsOneWidget);
    await tester.tap(find.text('Ver comprovante'));
    await tester.pumpAndSettle();
    expect(find.text('Comprovante Pix'), findsOneWidget);
    expect(find.textContaining('PIX-'), findsWidgets);
  });
}
