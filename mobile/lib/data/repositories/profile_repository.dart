import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants.dart';
import '../models/user_profile.dart';
import '../remote/api_client.dart';
import 'auth_repository.dart';

class ProfileRepository {
  ProfileRepository(this._api, this._auth);

  final ApiClient _api;
  final AuthRepository _auth;

  Future<UserProfile> me() async {
    final json = await _api.getJson('/me');
    return _withResolvedPhoto(_interpretUser(json));
  }

  Future<UserProfile> update({
    required String name,
    required String email,
    required String phone,
  }) async {
    final json = await _api.putJson('/profile', data: {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
    });
    final user = await _withResolvedPhoto(_interpretUser(json));
    await _auth.saveUser(user);
    return user;
  }

  Future<UserProfile> uploadPhoto(String filePath) async {
    final file = File(filePath);
    await _validatePhoto(file);

    final json = await _api.uploadPhoto(
      '/profile/photo',
      filePath: filePath,
      fileName: p.basename(filePath),
    );
    final user = await _withResolvedPhoto(_interpretUser(json));
    await _auth.saveUser(user);

    final remote = user.photoUrl;
    if (remote == null || remote.isEmpty) return user;
    try {
      final bytes = await _api.downloadBytes(remote);
      if (bytes.isEmpty) throw ApiException('Foto dari server kosong.');
      final dir = await getApplicationDocumentsDirectory();
      final target = File(p.join(dir.path, 'profile_${user.id}.jpg'));
      await target.writeAsBytes(bytes, flush: true);
      await _auth.savePhotoPath(user.id, target.path);
    } on ApiException {
      // Unggahan berhasil; salinan lokal gagal dibuat. Avatar memakai URL
      // server sehingga pengguna tidak melihat kegagalan palsu.
      await _auth.clearPhotoPath(user.id);
    }
    return user;
  }

  Future<UserProfile> deletePhoto(String? currentPhotoUrl) async {
    final json = await _api.deleteJson('/profile/photo');
    final user = _interpretUser(json);
    await _auth.saveUser(user);
    await _auth.clearPhotoPath(user.id);
    await _auth.clearPhotoUrl(user.id);
    return user;
  }

  Future<void> _validatePhoto(File file) async {
    if (!await file.exists()) {
      throw ApiException('Berkas foto tidak ditemukan.');
    }
    final extension = p.extension(file.path).toLowerCase();
    if (extension != '.jpg' && extension != '.jpeg' && extension != '.png') {
      throw ApiException('Format foto harus JPG atau PNG.');
    }
    final length = await file.length();
    if (length == 0) {
      throw ApiException('Berkas foto kosong.');
    }
    if (length > AppConstants.photoMaxBytes) {
      throw ApiException(
        'Ukuran foto terlalu besar. Maksimal 2 MB.',
        statusCode: 413,
      );
    }
  }

  /// `photo_url` dari Laravel memakai `APP_URL`, yang bisa menunjuk
  /// `localhost`/`127.0.0.1`. Samakan dengan alamat API yang sedang dipakai.
  Future<UserProfile> _withResolvedPhoto(UserProfile user) async {
    final raw = user.photoUrl;
    if (raw == null || raw.isEmpty) return user;
    return UserProfile(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      photoUrl: await _api.resolveUrl(raw),
    );
  }

  UserProfile _interpretUser(Map<String, dynamic> json) {
    final raw = json['user'];
    if (raw is! Map) {
      throw ApiException('Respons server tidak valid.');
    }
    return UserProfile.fromJson(Map<String, dynamic>.from(raw));
  }
}
