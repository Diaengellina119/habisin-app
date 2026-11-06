import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../local/app_database.dart';
import '../models/user_profile.dart';
import '../remote/api_client.dart';
import 'auth_repository.dart';

class ProfileRepository {
  ProfileRepository(this._db, this._api, this._auth);

  final AppDatabase _db;
  final ApiClient _api;
  final AuthRepository _auth;

  Future<UserProfile> me() async {
    final json = await _api.getJson('/me');
    return _interpretUser(json);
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
    final user = _interpretUser(json);
    await _auth.saveUser(user);
    return user;
  }

  Future<UserProfile> uploadPhoto(String filePath) async {
    final json = await _api.uploadPhoto(
      '/profile/photo',
      filePath: filePath,
      fileName: p.basename(filePath),
    );
    final user = _interpretUser(json);
    await _auth.saveUser(user);
    final url = user.photoUrl;
    if (url == null) return user;
    final bytes = await _api.downloadBytes(url);
    final dir = await getApplicationDocumentsDirectory();
    final target = File(p.join(dir.path, 'profile_${user.id}.jpg'));
    await target.writeAsBytes(bytes, flush: true);
    await _auth.savePhotoPath(user.id, target.path);
    return user;
  }

  Future<UserProfile> deletePhoto(String? currentPhotoUrl) async {
    final json = await _api.deleteJson('/profile/photo');
    return _interpretUser(json);
  }

  UserProfile _interpretUser(Map<String, dynamic> json) {
    final raw = json['user'];
    if (raw is! Map) {
      throw ApiException('Respons server tidak valid.');
    }
    return UserProfile.fromJson(Map<String, dynamic>.from(raw));
  }
}
