import '../local/app_database.dart';
import '../local/session_store.dart';
import '../models/app_session.dart';
import '../models/user_profile.dart';
import '../remote/api_client.dart';
import '../repositories/notification_repository.dart';
import '../repositories/pantry_repository.dart';
import '../../core/constants.dart';
import '../../services/notification_service.dart';

class AuthRepository {
  AuthRepository(
    this._db,
    this._api,
    this._sessionStore,
    this._notifications,
    this._pantry,
    this._logs,
  );

  final AppDatabase _db;
  final ApiClient _api;
  final SessionStore _sessionStore;
  final NotificationService _notifications;
  final PantryRepository _pantry;
  final NotificationRepository _logs;

  Future<AppSession> loadLocalSession() async {
    final token = await _sessionStore.readToken();
    final userId = await _db.getMetaInt(AppConstants.metaCurrentUserId);
    if (token == null || token.isEmpty || userId == null) {
      return const AppSession.empty();
    }
    return AppSession(
      userId: userId,
      name: await _db.getMeta(AppConstants.metaCurrentUserName),
      email: await _db.getMeta(AppConstants.metaCurrentUserEmail),
      phone: await _db.getMeta(AppConstants.metaCurrentUserPhone),
      photoPath: await _db.getMeta(AppConstants.photoPathKey(userId)),
      photoUrl: await _db.getMeta(AppConstants.photoUrlKey(userId)),
      tokenExpired:
          await _db.getMeta(AppConstants.metaSessionExpired) == '1',
    );
  }

  Future<AppSession> login({
    required String identifier,
    required String password,
  }) async {
    final json = await _api.postJson('/login', data: {
      'identifier': identifier.trim(),
      'password': password,
    });
    return _consumeAuthResponse(json);
  }

  /// Daftar akun saja: akun dibuat di server tanpa membuat sesi lokal.
  /// Pengguna harus masuk sendiri lewat [login] setelah ini.
  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _api.postJson('/register', data: {
      'name': name.trim(),
      'phone': phone.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<AppSession> _consumeAuthResponse(Map<String, dynamic> json) async {
    final token = json['token'] as String?;
    final rawUser = json['user'];
    if (token == null || rawUser is! Map) {
      throw ApiException('Respons server tidak valid.');
    }
    final user = UserProfile.fromJson(Map<String, dynamic>.from(rawUser));
    await _sessionStore.writeToken(token);
    await _db.removeMeta(AppConstants.metaSessionExpired);
    await _persistUser(user);
    await _logs.ensureWelcome(user.id);
    await _logs.syncExpiryLog(user.id, DateTime.now());
    await _notifications.cancelAll();
    final active = await _pantry.active(user.id);
    await _notifications.rescheduleAll(active);
    return AppSession(
      userId: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      photoPath: await _db.getMeta(AppConstants.photoPathKey(user.id)),
      photoUrl: await _db.getMeta(AppConstants.photoUrlKey(user.id)),
    );
  }

  Future<void> _persistUser(UserProfile user) async {
    await _db.setMeta(AppConstants.metaCurrentUserId, user.id.toString());
    await _db.setMeta(AppConstants.metaCurrentUserName, user.name);
    await _db.setMeta(AppConstants.metaCurrentUserEmail, user.email);
    await _db.setMeta(AppConstants.metaCurrentUserPhone, user.phone);
  }

  Future<void> saveUser(UserProfile user) async {
    await _persistUser(user);
    final photoUrl = user.photoUrl;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      await _db.setMeta(AppConstants.photoUrlKey(user.id), photoUrl);
    }
  }

  Future<void> savePhotoPath(int userId, String path) async {
    await _db.setMeta(AppConstants.photoPathKey(userId), path);
  }

  Future<void> savePhotoUrl(int userId, String url) async {
    await _db.setMeta(AppConstants.photoUrlKey(userId), url);
  }

  Future<void> clearPhotoPath(int userId) async {
    await _db.removeMeta(AppConstants.photoPathKey(userId));
  }

  Future<void> clearPhotoUrl(int userId) async {
    await _db.removeMeta(AppConstants.photoUrlKey(userId));
  }

  Future<void> logout() async {
    try {
      await _api.postJson('/logout');
    } catch (_) {
      // Gagal logout di server diabaikan (PRD 4.4).
    }
    await _sessionStore.clearToken();
    await _db.removeMeta(AppConstants.metaCurrentUserId);
    await _db.removeMeta(AppConstants.metaCurrentUserName);
    await _db.removeMeta(AppConstants.metaCurrentUserEmail);
    await _db.removeMeta(AppConstants.metaCurrentUserPhone);
    await _db.removeMeta(AppConstants.metaSessionExpired);
    await _notifications.cancelAll();
  }

  Future<void> forgotPassword(String email) async {
    await _api.postJson('/forgot-password', data: {
      'email': email.trim().toLowerCase(),
    });
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _api.postJson('/reset-password', data: {
      'email': email.trim().toLowerCase(),
      'code': code,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmation,
  }) async {
    await _api.postJson('/change-password', data: {
      'current_password': currentPassword,
      'password': newPassword,
      'password_confirmation': confirmation,
    });
  }

  Future<bool> hasToken() => _sessionStore.hasToken();
}
