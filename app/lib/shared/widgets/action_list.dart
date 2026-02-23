import 'package:flutter/material.dart';

class ActionListItem {
  const ActionListItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.accent,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color? accent;
  final VoidCallback? onTap;
}

/// A lightweight grouped list for primary navigation actions.
///
/// Design goals:
/// - clean + minimal (no heavy cards)
/// - clear tap targets
/// - subtle hierarchy and separators
class ActionList extends StatelessWidget {
  const ActionList({
    super.key,
    required this.items,
  });

  final List<ActionListItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: cs.surface,
      elevation: 0.5,
      shadowColor: cs.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            _ActionRow(
              item: items[i],
              showDivider: i != items.length - 1,
            ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.item,
    required this.showDivider,
  });

  final ActionListItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final accent = item.accent ?? cs.primary;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: accent),
          ),
          title: Text(
            item.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              item.subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.2,
              ),
            ),
          ),
          trailing: Icon(Icons.chevron_right, color: cs.outline),
          onTap: item.onTap,
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 16 + 38 + 12, // padding + leading + gap
            endIndent: 16,
            color: theme.dividerColor.withValues(alpha: 0.7),
          ),
      ],
    );
  }
}
