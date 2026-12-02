import 'package:flutter/material.dart';

import '../../../../core/application/services/saved_items_service.dart';
import '../../../../core/domain/entities/saved_hymn.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../widgets/saved_item_tiles.dart';

class SavedHymnsPage extends StatefulWidget {
  const SavedHymnsPage({
    required this.savedItemsService,
    required this.onOpenHymn,
    super.key,
  });

  final SavedItemsService savedItemsService;
  final ValueChanged<SavedHymn> onOpenHymn;

  @override
  State<SavedHymnsPage> createState() => _SavedHymnsPageState();
}

class _SavedHymnsPageState extends State<SavedHymnsPage> {
  late Future<List<SavedHymn>> _hymnsFuture;

  @override
  void initState() {
    super.initState();
    _hymnsFuture = widget.savedItemsService.getSavedHymns();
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
              title: 'Hinos salvos',
              subtitle: 'Seus hinos favoritos, reunidos em um só lugar.',
              onBack: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<SavedHymn>>(
                future: _hymnsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Não foi possível carregar os hinos.'),
                    );
                  }

                  final hymns = snapshot.data ?? const <SavedHymn>[];
                  if (hymns.isEmpty) {
                    return const Center(
                      child: Text('Seus hinos salvos aparecerão aqui.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: hymns.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final hymn = hymns[index];
                      return SavedHymnTile(
                        hymn: hymn,
                        onTap: () => widget.onOpenHymn(hymn),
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
