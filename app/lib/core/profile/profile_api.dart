import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import 'user_profile.dart';

class ProfileApi {
  const ProfileApi(this._dio);

  final Dio _dio;

  Future<ProfileStatus> fetchProfileStatus() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.profile);
    final data = response.data ?? const <String, dynamic>{};
    return ProfileStatus.fromJson(data);
  }

  Future<ProfileStatus> upsertBaseProfile({
    required String gender,
    required int heightCm,
    required double weightKg,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      ApiEndpoints.profile,
      data: {
        'gender': gender,
        'height_cm': heightCm,
        'weight_kg': weightKg,
      },
    );

    final data = response.data ?? const <String, dynamic>{};
    return ProfileStatus.fromJson(data);
  }
}

final profileApiProvider = Provider<ProfileApi>((ref) {
  return ProfileApi(ref.watch(dioProvider));
});

