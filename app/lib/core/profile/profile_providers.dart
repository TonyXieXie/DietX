import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import 'profile_api.dart';
import 'user_profile.dart';

class ProfileNotifier extends AsyncNotifier<ProfileStatus> {
  @override
  Future<ProfileStatus> build() async {
    final auth = ref.watch(authProvider);
    if (auth == null) {
      return const ProfileStatus(isComplete: false, profile: null);
    }

    return ref.watch(profileApiProvider).fetchProfileStatus();
  }

  Future<void> refresh() async {
    final auth = ref.read(authProvider);
    if (auth == null) {
      state = const AsyncData(ProfileStatus(isComplete: false, profile: null));
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(profileApiProvider).fetchProfileStatus(),
    );
  }

  Future<void> saveBaseInfo({
    required String gender,
    required int heightCm,
    required double weightKg,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(profileApiProvider).upsertBaseProfile(
            gender: gender,
            heightCm: heightCm,
            weightKg: weightKg,
          ),
    );
  }
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, ProfileStatus>(
  ProfileNotifier.new,
);

