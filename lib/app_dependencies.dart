import 'core/storage/cache_store.dart';
import 'core/storage/preferences_store.dart';
import 'features/banking/data/bank_api_data_source.dart';
import 'features/banking/data/bank_repository.dart';
import 'features/banking/data/memory_bank_api_data_source.dart';

class AppDependencies {
  const AppDependencies({
    required this.preferences,
    required this.bankRepository,
    required this.initiallyAuthenticated,
    required this.initiallyDark,
    required this.initiallyHideBalance,
  });

  final PreferencesStore preferences;
  final BankRepository bankRepository;
  final bool initiallyAuthenticated;
  final bool initiallyDark;
  final bool initiallyHideBalance;

  static Future<AppDependencies> production() async {
    final preferences = SharedPreferencesStore();
    final cache = await HiveCacheStore.open();
    final scenario = Uri.base.queryParameters['scenario'];
    return AppDependencies(
      preferences: preferences,
      bankRepository: BankRepository(
        DioBankApiDataSource(scenario: scenario),
        cache,
      ),
      initiallyAuthenticated:
          await preferences.readBool('session_authenticated') ?? false,
      initiallyDark: await preferences.readBool('dark_mode') ?? false,
      initiallyHideBalance: await preferences.readBool('hide_balance') ?? false,
    );
  }

  factory AppDependencies.memory({Duration delay = Duration.zero}) {
    final preferences = MemoryPreferencesStore();
    return AppDependencies(
      preferences: preferences,
      bankRepository: BankRepository(
        MemoryBankApiDataSource(delay: delay),
        MemoryCacheStore(),
      ),
      initiallyAuthenticated: false,
      initiallyDark: false,
      initiallyHideBalance: false,
    );
  }
}
