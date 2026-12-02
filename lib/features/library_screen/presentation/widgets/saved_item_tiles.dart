import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/domain/entities/saved_bible_verse.dart';
import '../../../../core/domain/entities/saved_hymn.dart';

class SavedHymnTile extends StatelessWidget {
  const SavedHymnTile({required this.hymn, required this.onTap, super.key});

  final SavedHymn hymn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: SizedBox(
        width: 44,
        child: Text(
          hymn.number.toString().padLeft(3, '0'),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(
        hymn.title,
        style: appTextStyles
            .readingStyle(theme.textTheme.titleMedium)
            .copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}

class SavedVerseTile extends StatelessWidget {
  const SavedVerseTile({required this.verse, required this.onTap, super.key});

  final SavedBibleVerse verse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      title: Text(
        verse.bookName,
        style: appTextStyles
            .readingStyle(theme.textTheme.titleMedium)
            .copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('Capítulo ${verse.chapter}, Versículo ${verse.verse}'),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
