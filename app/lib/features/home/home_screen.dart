import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/entitlements/entitlements_providers.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_providers.dart';
import '../chat/ui/chat_screen.dart';
import '../food_log/ui/food_log_screen.dart';
import '../goal_plan/ui/goal_plan_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;

  final _screens = const [
    GoalPlanScreen(),
    FoodLogScreen(),
    ChatScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DietX'),
        actions: [
          PopupMenuButton<_MenuAction>(
            icon: const Icon(Icons.palette_outlined),
            onSelected: (action) {
              switch (action) {
                case _MenuAction.themePure:
                  ref
                      .read(themeVariantProvider.notifier)
                      .setVariant(ThemeVariant.pure);
                case _MenuAction.themeNeutral:
                  ref
                      .read(themeVariantProvider.notifier)
                      .setVariant(ThemeVariant.neutral);
                case _MenuAction.themeSage:
                  ref
                      .read(themeVariantProvider.notifier)
                      .setVariant(ThemeVariant.sage);
                case _MenuAction.modeLight:
                  ref
                      .read(themeModeProvider.notifier)
                      .setMode(ThemeMode.light);
                case _MenuAction.modeDark:
                  ref
                      .read(themeModeProvider.notifier)
                      .setMode(ThemeMode.dark);
                case _MenuAction.modeSystem:
                  ref
                      .read(themeModeProvider.notifier)
                      .setMode(ThemeMode.system);
                case _MenuAction.refreshEntitlements:
                  {
                    final messenger = ScaffoldMessenger.of(context);
                    ref.read(entitlementsProvider.notifier).refresh().then((_) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(content: Text('权益已刷新')),
                          );
                        });
                  }
                case _MenuAction.syncNow:
                  {
                    final messenger = ScaffoldMessenger.of(context);
                    ref.read(syncManagerProvider).pullDefault().then((result) {
                          if (!mounted) return;
                          final foodCount = result
                                  .domains['food_entries']
                                  ?.items
                                  .length ??
                              0;
                          final sessionsCount =
                              result.domains['sessions']?.items.length ?? 0;
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                '同步完成：记录 $foodCount，会话 $sessionsCount',
                              ),
                            ),
                          );
                        });
                  }
                case _MenuAction.logout:
                  ref.read(authProvider.notifier).logout();
                  ref.read(syncCursorProvider.notifier).setCursor(null);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _MenuAction.themePure,
                child: Text('主题：纯净蓝'),
              ),
              const PopupMenuItem(
                value: _MenuAction.themeNeutral,
                child: Text('主题：中性灰'),
              ),
              const PopupMenuItem(
                value: _MenuAction.themeSage,
                child: Text('主题：清淡绿'),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _MenuAction.modeLight,
                child: Text('模式：浅色${themeMode == ThemeMode.light ? " ✓" : ""}'),
              ),
              PopupMenuItem(
                value: _MenuAction.modeDark,
                child: Text('模式：深色${themeMode == ThemeMode.dark ? " ✓" : ""}'),
              ),
              PopupMenuItem(
                value: _MenuAction.modeSystem,
                child: Text('模式：系统${themeMode == ThemeMode.system ? " ✓" : ""}'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: _MenuAction.refreshEntitlements,
                child: Text('刷新权益'),
              ),
              const PopupMenuItem(
                value: _MenuAction.syncNow,
                child: Text('立即同步'),
              ),
              const PopupMenuItem(
                value: _MenuAction.logout,
                child: Text('退出登录'),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: '计划',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: '记录',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: '教练',
          ),
        ],
      ),
    );
  }
}

enum _MenuAction {
  themePure,
  themeNeutral,
  themeSage,
  modeLight,
  modeDark,
  modeSystem,
  refreshEntitlements,
  syncNow,
  logout,
}
