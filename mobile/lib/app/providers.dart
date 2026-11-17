import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/constants.dart';
import '../data/local/app_database.dart';
import '../data/local/session_store.dart';
import '../data/models/app_notification.dart';
import '../data/models/app_session.dart';
import '../data/models/article.dart';
import '../data/models/category.dart';
import '../data/models/ingredient.dart';
import '../data/models/pantry_item.dart';
import '../data/models/recipe.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/backup_repository.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/pantry_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/recipe_repository.dart';
import '../data/repositories/savings_repository.dart';
import '../data/remote/api_client.dart';
import '../services/catalog_sync_service.dart';
import '../services/notification_service.dart';
import 'session_controller.dart';

/// Sumber tunggal database SQLite.
final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    db: ref.watch(databaseProvider),
    sessionStore: ref.watch(sessionStoreProvider),
  );
  client.onUnauthorized = () async {
    ref.read(sessionControllerProvider.notifier).markExpired();
  };
  return client;
});

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(databaseProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(databaseProvider)),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(databaseProvider)),
);

final pantryRepositoryProvider = Provider<PantryRepository>(
  (ref) => PantryRepository(
    ref.watch(databaseProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(notificationRepositoryProvider),
  ),
);

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => RecipeRepository(
    ref.watch(catalogRepositoryProvider),
    ref.watch(pantryRepositoryProvider),
    ref.watch(notificationRepositoryProvider),
  ),
);

final savingsRepositoryProvider = Provider<SavingsRepository>(
  (ref) => SavingsRepository(
    ref.watch(databaseProvider),
    ref.watch(pantryRepositoryProvider),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(databaseProvider),
    ref.watch(apiClientProvider),
    ref.watch(sessionStoreProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(pantryRepositoryProvider),
    ref.watch(notificationRepositoryProvider),
  ),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(
    ref.watch(apiClientProvider),
    ref.watch(authRepositoryProvider),
  ),
);

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => BackupRepository(
    ref.watch(databaseProvider),
    ref.watch(apiClientProvider),
    ref.watch(pantryRepositoryProvider),
    ref.watch(notificationRepositoryProvider),
    ref.watch(notificationServiceProvider),
  ),
);

final catalogSyncServiceProvider = Provider<CatalogSyncService>(
  (ref) => CatalogSyncService(
    ref.watch(databaseProvider),
    ref.watch(apiClientProvider),
  ),
);

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, AppSession>(
  SessionController.new,
);

/// Dinaikkan setiap data lokal berubah agar daftar dan ringkasan ikut segar.
final dataVersionProvider = NotifierProvider<DataVersionNotifier, int>(
  DataVersionNotifier.new,
);

class DataVersionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(catalogRepositoryProvider).categories();
});

final ingredientsProvider =
    FutureProvider.family<List<Ingredient>, int?>((ref, categoryId) {
  return ref.watch(catalogRepositoryProvider).ingredients(categoryId: categoryId);
});

final articlesProvider = FutureProvider<List<Article>>((ref) {
  return ref.watch(catalogRepositoryProvider).articles();
});

final articleProvider = FutureProvider.family<Article?, int>((ref, id) {
  return ref.watch(catalogRepositoryProvider).article(id);
});

final activePantryProvider = FutureProvider<List<PantryItem>>((ref) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return const [];
  return ref.watch(pantryRepositoryProvider).active(userId);
});

final pantryItemProvider =
    FutureProvider.family<PantryItem?, int>((ref, id) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return null;
  return ref.watch(pantryRepositoryProvider).byId(userId, id);
});

final pantryCountProvider = FutureProvider<int>((ref) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return 0;
  return ref.watch(pantryRepositoryProvider).countAll(userId);
});

final homeTotalsProvider = FutureProvider<Map<String, num>>((ref) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return const {'idr': 0, 'co2e': 0};
  return ref
      .watch(savingsRepositoryProvider)
      .homeTotals(userId, DateTime.now());
});

final notificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return const [];
  return ref.watch(notificationRepositoryProvider).forUser(userId);
});

final unreadNotificationsProvider = FutureProvider<int>((ref) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return 0;
  return ref.watch(notificationRepositoryProvider).unreadCount(userId);
});

final recipesProvider = FutureProvider.family<List<RecipeWithMatch>,
    ({int? categoryId, String query})>((ref, args) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return const [];
  return ref.watch(recipeRepositoryProvider).list(
        userId,
        categoryId: args.categoryId,
        query: args.query,
      );
});

final recipeDetailProvider =
    FutureProvider.family<RecipeDetail?, int>((ref, id) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) return null;
  return ref.watch(recipeRepositoryProvider).detail(userId, id);
});

final recipesWithIngredientProvider =
    FutureProvider.family<List<Recipe>, int>((ref, ingredientId) {
  return ref
      .watch(catalogRepositoryProvider)
      .recipesContainingIngredient(ingredientId);
});

final savingsSummaryProvider =
    FutureProvider.family<SavingsSummary, SavingsPeriod>((ref, period) async {
  ref.watch(dataVersionProvider);
  final session = await ref.watch(sessionControllerProvider.future);
  final userId = session.userId;
  if (userId == null) {
    return SavingsSummary(
      cookedCount: 0,
      wastedCount: 0,
      co2Bars: period == SavingsPeriod.month
          ? List.generate(4, (i) => BarPoint('Mg ${i + 1}', 0))
          : const [],
      idrBars: period == SavingsPeriod.month
          ? List.generate(4, (i) => BarPoint('Mg ${i + 1}', 0))
          : const [],
    );
  }
  return ref
      .watch(savingsRepositoryProvider)
      .summary(userId, period, DateTime.now());
});

final breakdownProvider = FutureProvider.family<List<PantryItem>, SavingsPeriod>(
  (ref, period) async {
    ref.watch(dataVersionProvider);
    final session = await ref.watch(sessionControllerProvider.future);
    final userId = session.userId;
    if (userId == null) return const [];
    return ref
        .watch(savingsRepositoryProvider)
        .breakdown(userId, period, DateTime.now());
  },
);

final lastBackupProvider = FutureProvider<DateTime?>((ref) async {
  ref.watch(dataVersionProvider);
  return ref.watch(backupRepositoryProvider).lastBackupAt();
});

final apiBaseUrlProvider = FutureProvider<String>((ref) async {
  return ref.watch(apiClientProvider).baseUrl();
});

final notificationPermissionProvider = FutureProvider<bool>((ref) async {
  ref.watch(dataVersionProvider);
  return ref.watch(notificationServiceProvider).areNotificationsEnabled();
});

/// Saklar Notifikasi di Pengaturan (`app_meta.notif_enabled`, default aktif).
final notificationEnabledProvider = FutureProvider<bool>((ref) async {
  ref.watch(dataVersionProvider);
  final value =
      await ref.watch(databaseProvider).getMeta(AppConstants.metaNotifEnabled);
  return value == null || value == '1';
});

/// Versi aplikasi dibaca dari paket, bukan teks tetap (PRD 10.10).
final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  } catch (_) {
    return '1.0.0';
  }
});

/// Nilai versi katalog dan waktu sinkron terakhir untuk Pengaturan.
final catalogInfoProvider =
    FutureProvider<({int version, DateTime? lastSync})>((ref) async {
  ref.watch(dataVersionProvider);
  final db = ref.watch(databaseProvider);
  return (
    version: await db.getMetaInt(AppConstants.metaCatalogVersion) ?? 0,
    lastSync: DateTime.tryParse(
      await db.getMeta(AppConstants.metaLastSyncAt) ?? '',
    ),
  );
});
