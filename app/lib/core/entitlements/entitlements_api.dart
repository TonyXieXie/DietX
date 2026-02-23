import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class EntitlementsApi {
  const EntitlementsApi(this._dio);

  final Dio _dio;

  Future<Set<String>> fetchEntitlements() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.entitlements);
    final data = response.data ?? const <String, dynamic>{};
    final list = data['entitlements'] as List<dynamic>? ?? const [];
    return list.whereType<String>().toSet();
  }
}

final entitlementsApiProvider = Provider<EntitlementsApi>((ref) {
  return EntitlementsApi(ref.watch(dioProvider));
});

