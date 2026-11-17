import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'core/constants.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HabisinApp()));
}

class HabisinApp extends ConsumerStatefulWidget {
  const HabisinApp({super.key});

  @override
  ConsumerState<HabisinApp> createState() => _HabisinAppState();
}

class _HabisinAppState extends ConsumerState<HabisinApp>
    with WidgetsBindingObserver {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOnResume();
    }
  }

  /// PRD 9.6: saat aplikasi kembali aktif, perbarui status bahan,
  /// riwayat notifikasi, jadwal pengingat, dan katalog.
  Future<void> _refreshOnResume() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      await ref.read(databaseProvider).initialize();
      final session = await ref.read(sessionControllerProvider.future);
      final userId = session.userId;
      if (userId == null || !mounted) return;

      final now = DateTime.now();
      await ref.read(pantryRepositoryProvider).autoMarkWasted(userId, now);
      await ref
          .read(notificationRepositoryProvider)
          .syncExpiryLog(userId, now);
      final active = await ref.read(pantryRepositoryProvider).active(userId);
      await ref.read(notificationServiceProvider).rescheduleAll(active);

      final result = await ref.read(catalogSyncServiceProvider).trySync();
      if (!mounted) return;
      if (result?.updated == true) {
        ref.read(dataVersionProvider.notifier).bump();
      }
      ref.read(dataVersionProvider.notifier).bump();
    } catch (error) {
      debugPrint('Penyegaran saat aplikasi aktif gagal: $error');
    } finally {
      _refreshing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
