import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import 'entitlements_api.dart';

class EntitlementsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final auth = ref.watch(authProvider);
    if (auth == null) {
      return <String>{};
    }

    final api = ref.watch(entitlementsApiProvider);
    return api.fetchEntitlements();
  }

  Future<void> refresh() async {
    final auth = ref.read(authProvider);
    if (auth == null) {
      state = const AsyncData(<String>{});
      return;
    }

    final api = ref.read(entitlementsApiProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(api.fetchEntitlements);
  }
}

final entitlementsProvider =
    AsyncNotifierProvider<EntitlementsNotifier, Set<String>>(
  EntitlementsNotifier.new,
);

