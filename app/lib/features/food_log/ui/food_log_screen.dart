import 'package:flutter/material.dart';

import '../../../shared/widgets/action_list.dart';

class FoodLogScreen extends StatelessWidget {
  const FoodLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.secondary.withValues(alpha: 0.08),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
          ),
        ),
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text(
              '记录',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '尽量少输入：点击、滑动即可完成大部分记录。',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _FoodHeroCard(
              title: '今天还没有记录',
              subtitle: '拍照识别或快速添加常用食物。',
              onTap: () {},
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _QuickChip(
                  label: '快速记录',
                  icon: Icons.flash_on_outlined,
                  onTap: () {},
                ),
                const SizedBox(width: 10),
                _QuickChip(
                  label: '拍照识别',
                  icon: Icons.camera_alt_outlined,
                  onTap: () {},
                ),
                const SizedBox(width: 10),
                _QuickChip(
                  label: '今日记录',
                  icon: Icons.today_outlined,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              '饮食记录',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            ActionList(
              items: [
                ActionListItem(
                  title: '快速记录',
                  subtitle: '常用食物与最近记录一键加入',
                  icon: Icons.flash_on_outlined,
                  accent: cs.secondary,
                  onTap: () {},
                ),
                ActionListItem(
                  title: '拍照识别',
                  subtitle: '上传照片获取热量估算并确认',
                  icon: Icons.camera_alt_outlined,
                  accent: cs.primary,
                  onTap: () {},
                ),
                ActionListItem(
                  title: '今日记录',
                  subtitle: '查看当天摄入与偏差',
                  icon: Icons.today_outlined,
                  accent: cs.tertiary,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              '提示：识别结果为估算值，保存前建议确认份量。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FoodHeroCard extends StatelessWidget {
  const _FoodHeroCard({
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: cs.surface,
      elevation: 0.8,
      shadowColor: cs.secondary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cs.secondary.withValues(alpha: 0.20),
                      cs.secondary.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.restaurant_outlined, color: cs.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: 0.0,
                        minHeight: 6,
                        backgroundColor: cs.secondary.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(cs.secondary),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.icon,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: cs.secondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
