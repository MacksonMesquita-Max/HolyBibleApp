import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

class ReadingVerseHighlight extends StatelessWidget {
  const ReadingVerseHighlight({
    required this.isSelected,
    required this.onTap,
    required this.child,
    super.key,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.verseHighlight : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
