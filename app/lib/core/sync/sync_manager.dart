import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sync_api.dart';

class SyncCursorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setCursor(String? value) => state = value;
}

final syncCursorProvider =
    NotifierProvider<SyncCursorNotifier, String?>(SyncCursorNotifier.new);

class SyncManager {
  SyncManager(this._ref);

  final Ref _ref;

  Future<SyncPullResponse> pullDefault() async {
    final api = _ref.read(syncApiProvider);
    final since = _ref.read(syncCursorProvider);

    final response = await api.pull(
      since: since,
      domains: const ['food_entries', 'sessions'],
    );

    if (response.nextSince.isNotEmpty) {
      _ref.read(syncCursorProvider.notifier).setCursor(response.nextSince);
    }

    return response;
  }
}

final syncManagerProvider = Provider<SyncManager>((ref) {
  return SyncManager(ref);
});
