import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class SyncDomainPayload {
  const SyncDomainPayload({required this.items, required this.deleted});

  final List<dynamic> items;
  final List<String> deleted;
}

class SyncPullResponse {
  const SyncPullResponse({
    required this.domains,
    required this.nextSince,
  });

  final Map<String, SyncDomainPayload> domains;
  final String nextSince;
}

class SyncApi {
  const SyncApi(this._dio);

  final Dio _dio;

  Future<SyncPullResponse> pull({
    String? since,
    required List<String> domains,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.syncPull,
      data: {
        'since': since,
        'domains': domains,
      },
    );

    final data = response.data ?? const <String, dynamic>{};
    final nextSince = data['next_since'] as String? ?? '';
    final rawDomains = data['domains'] as Map<String, dynamic>? ?? const {};

    final parsed = <String, SyncDomainPayload>{};
    for (final entry in rawDomains.entries) {
      final payload = entry.value as Map<String, dynamic>? ?? const {};
      final items = payload['items'] as List<dynamic>? ?? const [];
      final deleted = (payload['deleted'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList();
      parsed[entry.key] = SyncDomainPayload(items: items, deleted: deleted);
    }

    return SyncPullResponse(domains: parsed, nextSince: nextSince);
  }

  Future<void> push({
    required Map<String, Map<String, Object?>> domains,
  }) async {
    await _dio.post<void>(
      ApiEndpoints.syncPush,
      data: {
        'domains': domains,
      },
    );
  }
}

final syncApiProvider = Provider<SyncApi>((ref) {
  return SyncApi(ref.watch(dioProvider));
});

