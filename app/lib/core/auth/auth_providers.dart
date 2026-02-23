import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_state.dart';

class AuthNotifier extends Notifier<AuthState?> {
  @override
  AuthState? build() => null;

  void setAuth(AuthState value) => state = value;

  void logout() => state = null;
}

final authProvider = NotifierProvider<AuthNotifier, AuthState?>(AuthNotifier.new);
