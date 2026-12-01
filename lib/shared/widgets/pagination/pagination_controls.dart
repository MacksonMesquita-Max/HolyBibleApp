import 'package:flutter/material.dart';

/// Controles de paginação reutilizáveis.
///
/// Exibe um botão de página anterior, a indicação da página atual
/// (ex.: `3 de 12`) e um botão de próxima página. Os botões são
/// automaticamente desabilitados nos limites da paginação.
class PaginationControls extends StatelessWidget {
  const PaginationControls({
    required this.currentPage,
    required this.totalPages,
    this.onPrevious,
    this.onNext,
    super.key,
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  bool get _hasPrevious => currentPage > 1;
  bool get _hasNext => currentPage < totalPages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Página anterior',
          onPressed: _hasPrevious ? onPrevious : null,
          icon: const Icon(Icons.chevron_left_rounded),
          color: colorScheme.primary,
          disabledColor: colorScheme.onSurfaceVariant,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '$currentPage de $totalPages',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Próxima página',
          onPressed: _hasNext ? onNext : null,
          icon: const Icon(Icons.chevron_right_rounded),
          color: colorScheme.primary,
          disabledColor: colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
