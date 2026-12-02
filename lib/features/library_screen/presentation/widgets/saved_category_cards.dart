import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';

class SavedHymnsCard extends StatelessWidget {
  const SavedHymnsCard({required this.count, required this.onTap, super.key});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SavedCategoryCard(
      icon: Icons.library_music_outlined,
      title: 'Hinos salvos',
      countLabel: '$count ${count == 1 ? 'hino' : 'hinos'}',
      onTap: onTap,
    );
  }
}

class SavedVersesCard extends StatelessWidget {
  const SavedVersesCard({required this.count, required this.onTap, super.key});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SavedCategoryCard(
      icon: Icons.bookmark_border_rounded,
      title: 'Versículos salvos',
      countLabel: '$count ${count == 1 ? 'passagem' : 'passagens'}',
      onTap: onTap,
    );
  }
}

class _SavedCategoryCard extends StatelessWidget {
  const _SavedCategoryCard({
    required this.icon,
    required this.title,
    required this.countLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    icon,
                    color: theme.colorScheme.onSurface,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: appTextStyles
                          .readingStyle(theme.textTheme.titleMedium)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      countLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurface,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
