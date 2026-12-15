import 'core/observability/app_telemetry.dart';
import 'core/config/app_config.dart';
import 'core/storage/namespaced_preferences_store.dart';
import 'features/cards/data/card_repository.dart';
import 'core/storage/cache_store.dart';
import 'features/notifications/domain/notification_service.dart';
import 'features/notifications/data/platform_notification_service.dart';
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
    this.cache,
    this.telemetry = const DisabledTelemetry(),
    this.initiallyCardFrozen = false,
    this.notificationService = const SilentNotificationService(),
  });

  final PreferencesStore preferences;
  final BankRepository bankRepository;
  final bool initiallyAuthenticated;
  final bool initiallyDark;
  final bool initiallyHideBalance;
  final CacheStore? cache;
  final AppTelemetry telemetry;
  final bool initiallyCardFrozen;
  final NotificationService notificationService;

  static Future<AppDependencies> production({
    AppConfig? config,
    AppTelemetry telemetry = const DisabledTelemetry(),
  }) async {
    final settings = config ?? AppConfig.fromEnvironment();
    settings.validate();
    final preferences = NamespacedPreferencesStore(
      SharedPreferencesStore(),
      settings.storageNamespace,
    );
    final cache = await HiveCacheStore.open(
      namespace: settings.storageNamespace,
    );
    final scenario = settings.scenarioFor(Uri.base);
    return AppDependencies(
      preferences: preferences,
      cache: cache,
      telemetry: telemetry,
      notificationService: await createPlatformNotificationService(),
      initiallyCardFrozen: await CardRepository(preferences).loadFrozen(),
      bankRepository: BankRepository(
        DioBankApiDataSource(baseUrl: settings.apiBaseUrl, scenario: scenario),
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
      cache: MemoryCacheStore(),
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
