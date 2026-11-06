import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../data/models/app_session.dart';
import '../data/models/user_profile.dart';
import 'providers.dart';

/// Status sesi lokal. Token tetap disimpan di secure storage.
class SessionController extends AsyncNotifier<AppSession> {
  @override
  Future<AppSession> build() {
    return ref.read(authRepositoryProvider).loadLocalSession();
  }

  Future<void> refreshLocal() async {
    state = AsyncData(await ref.read(authRepositoryProvider).loadLocalSession());
  }

  Future<AppSession> login({
    required String identifier,
    required String password,
  }) async {
    final session = await ref.read(authRepositoryProvider).login(
          identifier: identifier,
          password: password,
        );
    state = AsyncData(session);
    ref.read(dataVersionProvider.notifier).bump();
    return session;
  }

  Future<AppSession> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final session = await ref.read(authRepositoryProvider).register(
          name: name,
          phone: phone,
          email: email,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
    state = AsyncData(session);
    ref.read(dataVersionProvider.notifier).bump();
    return session;
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(AppSession.empty());
    ref.read(dataVersionProvider.notifier).bump();
  }

  /// Dipanggil ApiClient saat server membalas 401.
  void markExpired() {
    final current = state.value;
    if (current == null || !current.isLoggedIn) return;
    if (current.tokenExpired) return;
    state = AsyncData(current.copyWith(tokenExpired: true));
  }

  Future<void> updateLocalProfile(UserProfile user) async {
    final current = state.value;
    if (current == null) return;
    await ref.read(authRepositoryProvider).saveUser(user);
    state = AsyncData(
      current.copyWith(
        name: user.name,
        email: user.email,
        phone: user.phone,
      ),
    );
  }

  Future<void> updatePhotoPath(int userId, String path) async {
    await ref.read(authRepositoryProvider).savePhotoPath(userId, path);
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(photoPath: path));
  }

  Future<void> clearPhotoPath(int userId) async {
    final db = ref.read(databaseProvider);
    await db.removeMeta(AppConstants.photoPathKey(userId));
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      AppSession(
        userId: current.userId,
        name: current.name,
        email: current.email,
        phone: current.phone,
        photoPath: null,
        tokenExpired: current.tokenExpired,
      ),
    );
  }
}
