import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/icon_action_button.dart';
import '../../application/use_cases/get_random_hymn_use_case.dart';
import '../../domain/entities/random_hymn.dart';

class HymnSuggestionCard extends StatefulWidget {
  const HymnSuggestionCard({
    required this.getRandomHymnUseCase,
    required this.onOpenHymns,
    super.key,
  });

  final GetRandomHymnUseCase getRandomHymnUseCase;
  final VoidCallback onOpenHymns;

  @override
  State<HymnSuggestionCard> createState() => _HymnSuggestionCardState();
}

class _HymnSuggestionCardState extends State<HymnSuggestionCard> {
  late Future<RandomHymn> _hymnFuture;

  @override
  void initState() {
    super.initState();
    _hymnFuture = widget.getRandomHymnUseCase.execute();
  }

  void _reload() {
    setState(() {
      _hymnFuture = widget.getRandomHymnUseCase.execute();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'LOUVE AO SENHOR',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                'Hinos para você',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appTextStyles
                    .readingStyle(theme.textTheme.titleLarge)
                    .copyWith(
                      fontSize: 23,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.onOpenHymns,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ver todos',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: theme.colorScheme.onSurface,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onOpenHymns,
            borderRadius: BorderRadius.circular(24),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.hymnCardStart, AppColors.hymnCardEnd],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -32,
                    right: -14,
                    child: Transform.rotate(
                      angle: -0.2,
                      child: Icon(
                        Icons.music_note_rounded,
                        size: 190,
                        color: AppColors.hymnCardForeground.withValues(
                          alpha: 0.06,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: FutureBuilder<RandomHymn>(
                      future: _hymnFuture,
                      builder: (context, snapshot) {
                        final isLoading =
                            snapshot.connectionState == ConnectionState.waiting;
                        final hymn = snapshot.data;
                        final hasError =
                            snapshot.hasError || (!isLoading && hymn == null);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.hymnCardForeground.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.music_note_rounded,
                                size: 20,
                                color: AppColors.hymnCardForeground,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (isLoading)
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.hymnCardForeground,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Buscando um hino...',
                                    style: appTextStyles
                                        .readingStyle(
                                          theme.textTheme.titleMedium,
                                        )
                                        .copyWith(
                                          color: AppColors.hymnCardForeground,
                                        ),
                                  ),
                                ],
                              )
                            else if (hasError)
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Não foi possível carregar o hino.',
                                      style: appTextStyles
                                          .readingStyle(
                                            theme.textTheme.titleMedium,
                                          )
                                          .copyWith(
                                            color: AppColors.hymnCardForeground,
                                          ),
                                    ),
                                  ),
                                  IconActionButton(
                                    icon: Icons.refresh_rounded,
                                    tooltip: 'Tentar novamente',
                                    onPressed: _reload,
                                    visualDensity: VisualDensity.compact,
                                    style: IconButton.styleFrom(
                                      foregroundColor:
                                          AppColors.hymnCardForeground,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                hymn!.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: appTextStyles
                                    .readingStyle(theme.textTheme.titleLarge)
                                    .copyWith(
                                      color: AppColors.hymnCardForeground,
                                      fontWeight: FontWeight.w400,
                                      height: 1.2,
                                    ),
                              ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(
                                  Icons.music_note_rounded,
                                  size: 15,
                                  color: AppColors.hymnCardMuted,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Harpa Cristã · Hino aleatório',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.hymnCardMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
