import 'package:flutter/material.dart';

import '../models/surah_model.dart';
import '../models/surah_resume_model.dart';
import '../models/verse_model.dart';
import '../services/coran_service.dart';
import '../services/reading_settings_service.dart';
import '../services/tajweed_service.dart';
import '../services/quran_metadata_service.dart';
import '../widgets/reading_settings_sheet.dart';
import '../widgets/verse_modal.dart';
import '../widgets/ayah_renderer.dart';

/// Écran de lecture type "Mushaf" : une colonne de versets défilable.
class SurahDetailScreen extends StatefulWidget {
  final SurahResume surahResume;
  final int? initialVerseId;

  const SurahDetailScreen({
    super.key,
    required this.surahResume,
    this.initialVerseId,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  double _scale = 1.0;
  String _fontId = 'amiri_quran';
  bool _tajwidEnabled = true;
  bool _isLoadingSettings = true;
  double _baseScale = 1.0;

  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final scale = await ReadingSettingsService.instance.getMushafScale();
    final fontId = await ReadingSettingsService.instance.getArabicFontId();
    final tajwid = await ReadingSettingsService.instance.isTajwidEnabled();

    await Future.wait([
      TajweedService.instance.loadTajweedData(),
      QuranMetadataService.instance.loadMetadata(),
    ]);

    if (mounted) {
      setState(() {
        _scale = scale;
        _fontId = fontId;
        _tajwidEnabled = tajwid;
        _isLoadingSettings = false;
      });

      if (widget.initialVerseId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToVerse(widget.initialVerseId!);
        });
      }
    }
  }

  void _scrollToVerse(int verseId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _ayahKeys[verseId];
      if (key?.currentContext != null) {
        Scrollable.ensureVisible(
          key!.currentContext!,
          duration: const Duration(seconds: 1),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReadingSettingsSheet(
        currentScale: _scale,
        currentFontId: _fontId,
        currentTajwidEnabled: _tajwidEnabled,
        onSettingsChanged: (newScale, newFont, newTajwid) {
          setState(() {
            _scale = newScale;
            _fontId = newFont;
            _tajwidEnabled = newTajwid;
          });
        },
      ),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {
    _baseScale = _scale;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final newScale = (_baseScale * details.scale).clamp(
      ReadingSettingsService.instance.minScale,
      ReadingSettingsService.instance.maxScale,
    );
    setState(() {
      _scale = newScale;
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    ReadingSettingsService.instance.setMushafScale(_scale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.surahResume.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: _isLoadingSettings
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<Surah>(
              future: CoranService.instance.loadSurahById(
                widget.surahResume.id,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return const Center(child: Text('Erreur de chargement'));
                }

                final surah = snapshot.data!;

                return GestureDetector(
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onScaleEnd: _onScaleEnd,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    itemCount: surah.verses.length + 1, // +1 pour le header
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _SurahHeader(surah: surah);
                      }
                      final verse = surah.verses[index - 1];
                      final key = _ayahKeys.putIfAbsent(
                        verse.id,
                        () => GlobalKey(),
                      );

                      return AyahRenderer(
                        key: key,
                        verse: verse,
                        fontSize: 24.0 * _scale,
                        fontId: _fontId,
                        isTajwidEnabled: _tajwidEnabled,
                        onTap: () => _showVerseModal(context, surah, verse),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showVerseModal(BuildContext context, Surah surah, Verse verse) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => VerseModal(surah: surah, verse: verse),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  final Surah surah;

  const _SurahHeader({required this.surah});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(
                  color: theme.colorScheme.secondary.withOpacity(0.5),
                  width: 1,
                ),
              ),
            ),
            child: Text(
              '${surah.name} • ${surah.totalVerses} Versets',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Bismillah
          if (surah.id != 1 && surah.id != 9)
            const Text(
              'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
