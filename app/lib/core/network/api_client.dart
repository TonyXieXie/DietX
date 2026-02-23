import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import '../config/app_config.dart';

final dioProvider = Provider<Dio>((ref) {
  final auth = ref.watch(authProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  if (auth != null) {
    dio.options.headers['Authorization'] = 'Bearer ${auth.accessToken}';
  }

  return dio;
});
