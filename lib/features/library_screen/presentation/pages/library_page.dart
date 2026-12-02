import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/application/services/saved_items_service.dart';
import '../../../../shared/widgets/buttons/secondary_button.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../../../../shared/widgets/dialogs/confirmation_dialog.dart';
import '../widgets/profile_avatar_picker.dart';
import '../widgets/saved_category_cards.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({
    required this.savedItemsService,
    required this.onOpenSavedHymns,
    required this.onOpenSavedVerses,
    required this.onSignOut,
    required this.profilePhotoPath,
    required this.onProfilePhotoSelected,
    super.key,
  });

  final SavedItemsService savedItemsService;
  final Future<void> Function() onOpenSavedHymns;
  final Future<void> Function() onOpenSavedVerses;
  final Future<void> Function() onSignOut;
  final ValueListenable<String?> profilePhotoPath;
  final Future<void> Function(String sourcePath) onProfilePhotoSelected;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<(int, int)> _countsFuture;

  Future<void> _confirmSignOut() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Deseja sair do app?',
      message:
          'Sua sessão e todos os hinos e versículos salvos serão removidos deste dispositivo.',
      confirmLabel: 'Sair',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await widget.onSignOut();
  }

  @override
  void initState() {
    super.initState();
    _countsFuture = _loadCounts();
  }

  Future<(int, int)> _loadCounts() async {
    final hymns = await widget.savedItemsService.getSavedHymns();
    final verses = await widget.savedItemsService.getSavedVerses();
    return (hymns.length, verses.length);
  }

  Future<void> _openSavedHymns() async {
    await widget.onOpenSavedHymns();
    if (!mounted) return;
    setState(() {
      _countsFuture = _loadCounts();
    });
  }

  Future<void> _openSavedVerses() async {
    await widget.onOpenSavedVerses();
    if (!mounted) return;
    setState(() {
      _countsFuture = _loadCounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 28, 12, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeaderCard(
              eyebrow: 'Sua biblioteca',
              title: 'Guarde o que falou ao seu coração.',
              subtitle:
                  'Seus versículos, anotações e conteúdos favoritos em um só lugar.',
            ),
            const SizedBox(height: 24),
            ValueListenableBuilder<String?>(
              valueListenable: widget.profilePhotoPath,
              builder: (context, photoPath, _) => Center(
                child: ProfileAvatarPicker(
                  profilePhotoPath: photoPath,
                  onPhotoSelected: widget.onProfilePhotoSelected,
                ),
              ),
            ),
            const SizedBox(height: 24),
            FutureBuilder<(int, int)>(
              future: _countsFuture,
              builder: (context, snapshot) {
                final counts = snapshot.data ?? (0, 0);
                return Column(
                  children: [
                    SavedHymnsCard(count: counts.$1, onTap: _openSavedHymns),
                    const SizedBox(height: 12),
                    SavedVersesCard(count: counts.$2, onTap: _openSavedVerses),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            SecondaryButton(
              label: 'Sair do app',
              icon: Icons.logout,
              expand: true,
              onPressed: _confirmSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
