import 'package:flutter/material.dart';

import '../../../../core/application/services/saved_items_service.dart';
import '../../../../core/domain/entities/saved_bible_verse.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../widgets/saved_item_tiles.dart';

class SavedVersesPage extends StatefulWidget {
  const SavedVersesPage({
    required this.savedItemsService,
    required this.onOpenVerse,
    super.key,
  });

  final SavedItemsService savedItemsService;
  final ValueChanged<SavedBibleVerse> onOpenVerse;

  @override
  State<SavedVersesPage> createState() => _SavedVersesPageState();
}

class _SavedVersesPageState extends State<SavedVersesPage> {
  late Future<List<SavedBibleVerse>> _versesFuture;

  @override
  void initState() {
    super.initState();
    _versesFuture = widget.savedItemsService.getSavedVerses();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeaderCard(
              eyebrow: 'Sua biblioteca',
              title: 'Versículos salvos',
              subtitle: 'Retome a leitura a partir de uma passagem guardada.',
              onBack: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<SavedBibleVerse>>(
                future: _versesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Não foi possível carregar os versículos.'),
                    );
                  }

                  final verses = snapshot.data ?? const <SavedBibleVerse>[];
                  if (verses.isEmpty) {
                    return const Center(
                      child: Text('Seus versículos salvos aparecerão aqui.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: verses.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final verse = verses[index];
                      return SavedVerseTile(
                        verse: verse,
                        onTap: () => widget.onOpenVerse(verse),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
