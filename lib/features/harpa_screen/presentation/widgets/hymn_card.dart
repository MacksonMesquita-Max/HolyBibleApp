import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';

/// Card de lista para exibir um hino.
///
/// Mostra o número do hino (formatado com 3 dígitos), o título e uma
/// seta de navegação à direita.
class HymnCard extends StatelessWidget {
  const HymnCard({
    required this.number,
    required this.title,
    this.onTap,
    this.onSave,
    this.isSaved = false,
    super.key,
  });

  final int number;
  final String title;
  final VoidCallback? onTap;
  final VoidCallback? onSave;
  final bool isSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTextStyles = AppTextStyles.fromTheme(theme);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Text(
                number.toString().padLeft(3, '0'),
                style: appTextStyles
                    .readingStyle(theme.textTheme.titleMedium)
                    .copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: appTextStyles
                    .readingStyle(theme.textTheme.titleMedium)
                    .copyWith(fontWeight: FontWeight.w600, height: 1.2),
              ),
            ),
            const SizedBox(width: 12),
            if (onSave != null)
              IconButton(
                tooltip: isSaved ? 'Remover hino dos salvos' : 'Salvar hino',
                onPressed: onSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: colorScheme.primary,
                ),
              ),
            Icon(
              Icons.chevron_right_rounded,
              size: 28,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
