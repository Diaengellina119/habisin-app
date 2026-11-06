import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/constants.dart';
import '../local/app_database.dart';
import '../local/session_store.dart';

class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.errors = const {},
    this.offline = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;
  final bool offline;

  bool get isUnauthorized => statusCode == 401;

  String? firstError(String field) => errors[field]?.first;

  @override
  String toString() => message;
}

/// Klien HTTP dengan token Sanctum dan timeout 5 detik.
class ApiClient {
  ApiClient({required AppDatabase db, SessionStore? sessionStore})
      : _db = db,
        _sessionStore = sessionStore ?? SessionStore() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.defaultApiBaseUrl,
        connectTimeout: AppConstants.apiTimeout,
        sendTimeout: AppConstants.apiTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        headers: const {'Accept': 'application/json'},
        responseType: ResponseType.json,
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = await baseUrl();
          final token = await _sessionStore.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _sessionStore.clearToken();
            await _db.setMeta(AppConstants.metaSessionExpired, '1');
            await onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final AppDatabase _db;
  final SessionStore _sessionStore;
  late final Dio _dio;

  Future<void> Function()? onUnauthorized;

  SessionStore get sessionStore => _sessionStore;

  Future<String> baseUrl() async {
    final saved = await _db.getMeta(AppConstants.metaApiBaseUrl);
    if (saved == null || saved.trim().isEmpty) {
      return AppConstants.defaultApiBaseUrl;
    }
    return saved.trim().replaceAll(RegExp(r'/+$'), '');
  }

  Future<void> updateBaseUrl(String value) async {
    final normalized = value.trim().replaceAll(RegExp(r'/+$'), '');
    await _db.setMeta(
      AppConstants.metaApiBaseUrl,
      normalized.isEmpty ? AppConstants.defaultApiBaseUrl : normalized,
    );
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final response = await _request(() => _dio.get(path, queryParameters: query));
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? data,
  }) async {
    final response = await _request(() => _dio.post(path, data: data));
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> putJson(String path, {Object? data}) async {
    final response = await _request(() => _dio.put(path, data: data));
    return _asMap(response.data);
  }

  Future<void> delete(String path) async {
    await _request(() => _dio.delete(path));
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    final response = await _request(() => _dio.delete(path));
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> uploadPhoto(
    String path, {
    required String filePath,
    required String fileName,
  }) async {
    final form = FormData.fromMap({
      'photo': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    final response = await _request(
      () => _dio.post(path, data: form),
    );
    return _asMap(response.data);
  }

  Future<Uint8List> downloadBytes(String absoluteUrl) async {
    try {
      final response = await Dio(
        BaseOptions(
          connectTimeout: AppConstants.apiTimeout,
          receiveTimeout: AppConstants.apiTimeout,
          responseType: ResponseType.bytes,
        ),
      ).get<List<int>>(absoluteUrl);
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> _request(
    Future<Response<dynamic>> Function() call,
  ) async {
    try {
      return await call();
    } on DioException catch (error) {
      throw _mapError(error);
    } on FormatException {
      throw ApiException('Respons server tidak valid.');
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data == null || (data is String && data.trim().isEmpty)) {
      return const {};
    }
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException('Respons server tidak valid.');
  }

  ApiException _mapError(DioException error) {
    final type = error.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError ||
        type == DioExceptionType.unknown) {
      return ApiException('Butuh koneksi internet.', offline: true);
    }

    final response = error.response;
    final status = response?.statusCode;
    final data = response?.data;
    var message = 'Terjadi kesalahan, coba lagi.';
    final errors = <String, List<String>>{};
    if (data is Map) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage;
      }
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final value = entry.value;
          if (value is List) {
            errors[entry.key.toString()] = value.map((e) => e.toString()).toList();
          }
        }
        if (errors.isNotEmpty) {
          message = errors.values.first.first;
        }
      }
    }
    if (status == 401 && !errors.containsKey('auth')) {
      message = 'Sesi berakhir. Masuk ulang untuk mencadangkan data.';
    }
    return ApiException(message, statusCode: status, errors: errors);
  }
}
