import 'package:flutter/material.dart';

import '../../../../core/application/services/saved_items_service.dart';
import '../../../../core/domain/entities/saved_bible_verse.dart';
import '../../application/use_cases/get_daily_verse_use_case.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/exceptions/daily_verse_exception.dart';
import 'scripture_verse_card.dart';

class DailyVerseCard extends StatefulWidget {
  const DailyVerseCard({
    required this.getDailyVerseUseCase,
    required this.savedItemsService,
    super.key,
  });

  final GetDailyVerseUseCase getDailyVerseUseCase;
  final SavedItemsService savedItemsService;

  @override
  State<DailyVerseCard> createState() => _DailyVerseCardState();
}

class _DailyVerseCardState extends State<DailyVerseCard> {
  late Future<DailyVerse> _verseFuture;
  String? _bookmarkStatusKey;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _verseFuture = widget.getDailyVerseUseCase.execute();
  }

  void _reload() {
    setState(() {
      _verseFuture = widget.getDailyVerseUseCase.execute();
    });
  }

  SavedBibleVerse _savedVerse(DailyVerse verse) {
    return SavedBibleVerse(
      bookId: verse.bookId,
      bookName: verse.bookName,
      chapter: verse.chapter,
      verse: verse.verse,
      translationId: verse.translationId,
    );
  }

  void _loadBookmarkStatus(DailyVerse verse) {
    final savedVerse = _savedVerse(verse);
    if (_bookmarkStatusKey == savedVerse.key) return;

    _bookmarkStatusKey = savedVerse.key;
    widget.savedItemsService.isVerseSaved(savedVerse).then((isSaved) {
      if (mounted && _bookmarkStatusKey == savedVerse.key) {
        setState(() => _isBookmarked = isSaved);
      }
    });
  }

  Future<void> _toggleBookmark(DailyVerse verse) async {
    final savedVerse = _savedVerse(verse);
    try {
      final isSaved = await widget.savedItemsService.toggleVerse(savedVerse);
      if (mounted) {
        setState(() {
          _bookmarkStatusKey = savedVerse.key;
          _isBookmarked = isSaved;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o versículo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DailyVerse>(
      future: _verseFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ScriptureVerseCard(
            label: 'Versículo do dia',
            isLoading: true,
          );
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is DailyVerseException
              ? error.message
              : 'Não foi possível carregar o versículo.';

          return ScriptureVerseCard(
            label: 'Versículo do dia',
            errorMessage: message,
            onRetry: _reload,
          );
        }

        final verse = snapshot.data;
        if (verse == null) {
          return ScriptureVerseCard(
            label: 'Versículo do dia',
            errorMessage: 'Não foi possível carregar o versículo.',
            onRetry: _reload,
          );
        }

        _loadBookmarkStatus(verse);
        return ScriptureVerseCard(
          label: 'Versículo do dia',
          text: verse.text,
          reference: verse.reference,
          isBookmarked: _isBookmarked,
          onBookmark: () => _toggleBookmark(verse),
        );
      },
    );
  }
}
