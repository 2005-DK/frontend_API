import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';

/// URL de base de l'API, injectable via `--dart-define=API_BASE_URL=...`.
/// Par défaut pointe sur l'émulateur/serveur local XAMPP.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api/v1',
);

/// Client HTTP unique de l'application, avec injection automatique du token
/// et notification centralisée des 401 (session expirée).
class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.instance.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await SecureStorage.instance.clear();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._internal();

  late final Dio _dio;

  Dio get dio => _dio;

  /// Callback branché par le provider d'authentification pour rediriger
  /// vers /login lorsqu'une session expire (401).
  void Function()? onUnauthorized;
}
