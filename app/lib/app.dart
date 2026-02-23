import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_providers.dart';
import 'core/auth/auth_providers.dart';
import 'core/profile/profile_providers.dart';
import 'features/auth/ui/login_screen.dart';
import 'features/profile/ui/profile_setup_screen.dart';
import 'features/home/home_screen.dart';

class DietXApp extends ConsumerWidget {
  const DietXApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeVariant = ref.watch(themeVariantProvider);
    final themeMode = ref.watch(themeModeProvider);
    final auth = ref.watch(authProvider);

    return MaterialApp(
      title: 'DietX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(themeVariant),
      darkTheme: AppTheme.dark(themeVariant),
      themeMode: themeMode,
      home: auth == null ? const LoginScreen() : const _ProfileGate(),
    );
  }
}

class _ProfileGate extends ConsumerWidget {
  const _ProfileGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(profileProvider);

    return status.when(
      data: (value) {
        if (!value.isComplete) {
          return ProfileSetupScreen(initial: value.profile);
        }
        return const HomeScreen();
      },
      loading: () => const _GateLoading(),
      error: (e, _) => _GateError(error: e.toString()),
    );
  }
}

class _GateLoading extends StatelessWidget {
  const _GateLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _GateError extends ConsumerWidget {
  const _GateError({required this.error});

  final String error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '加载基础信息失败',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(error, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(profileProvider.notifier).refresh(),
              child: const Text('重试'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              child: const Text('退出登录'),
            ),
          ],
        ),
      ),
    );
  }
}
