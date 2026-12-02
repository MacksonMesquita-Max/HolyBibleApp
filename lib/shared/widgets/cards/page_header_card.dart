import 'package:flutter/material.dart';

import '../buttons/app_back_button.dart';

class PageHeaderCard extends StatelessWidget {
  const PageHeaderCard({
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.onBack,
    super.key,
  });

  final String title;
  final String subtitle;
  final String? eyebrow;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: theme.scaffoldBackgroundColor,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (onBack != null) AppBackButton(onPressed: onBack!),
            if (eyebrow case final eyebrow?)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  eyebrow.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
