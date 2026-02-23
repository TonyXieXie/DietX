import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import 'auth_state.dart';

class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  Future<AuthState> register({
    required String phone,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: {
        'phone': phone,
      },
    );

    final data = response.data ?? const <String, dynamic>{};
    final userId = data['user_id'] as String?;
    final accessToken = data['access_token'] as String?;
    if (userId == null || accessToken == null) {
      throw StateError('Invalid register response');
    }

    return AuthState(userId: userId, accessToken: accessToken);
  }

  Future<AuthState> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    final data = response.data ?? const <String, dynamic>{};
    final userId = data['user_id'] as String?;
    final accessToken = data['access_token'] as String?;
    if (userId == null || accessToken == null) {
      throw StateError('Invalid login response');
    }

    return AuthState(userId: userId, accessToken: accessToken);
  }
}

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(dioProvider));
});
