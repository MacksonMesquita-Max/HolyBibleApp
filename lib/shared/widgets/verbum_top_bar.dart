import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';
import 'buttons/icon_action_button.dart';

class VerbumTopBar extends StatefulWidget implements PreferredSizeWidget {
  const VerbumTopBar({
    required this.logoAsset,
    required this.onSearch,
    this.profilePhotoPath,
    this.showSaveAction = false,
    this.onSave,
    super.key,
  });

  static const double height = 64;

  final String logoAsset;
  final VoidCallback onSearch;
  final String? profilePhotoPath;
  final bool showSaveAction;
  final Future<bool> Function()? onSave;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  State<VerbumTopBar> createState() => _VerbumTopBarState();
}

class _VerbumTopBarState extends State<VerbumTopBar> {
  bool _isSaved = false;
  bool _isSaving = false;

  Future<void> _save() async {
    final onSave = widget.onSave;
    if (_isSaving || onSave == null) return;

    setState(() => _isSaving = true);
    var saved = false;
    try {
      saved = await onSave();
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    setState(() {
      if (saved) _isSaved = true;
      _isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      toolbarHeight: VerbumTopBar.height,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SvgPicture.asset(widget.logoAsset, width: 36, height: 36),
          ),
          const SizedBox(width: 10),
          Text(
            'Verbum',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      actions: [
        if (widget.showSaveAction)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconActionButton(
              icon: _isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              tooltip: _isSaved
                  ? 'Salvo na biblioteca'
                  : 'Salvar na biblioteca',
              onPressed: _isSaving ? null : _save,
              style: IconButton.styleFrom(
                foregroundColor: _isSaved
                    ? AppColors.white
                    : theme.colorScheme.onSurfaceVariant,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: IconActionButton(
            icon: Icons.search_rounded,
            tooltip: 'Buscar',
            onPressed: widget.onSearch,
            style: IconButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurfaceVariant,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            key: const ValueKey('top-bar-profile-avatar'),
            radius: 16,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            backgroundImage: widget.profilePhotoPath == null
                ? null
                : FileImage(File(widget.profilePhotoPath!)),
            child: widget.profilePhotoPath == null
                ? Icon(
                    Icons.person_outline_rounded,
                    size: 19,
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                : null,
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
