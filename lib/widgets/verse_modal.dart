import 'package:flutter/material.dart';

import '../models/surah_model.dart';
import '../models/verse_model.dart';
import '../models/similar_verse.dart';
import '../models/surah_resume_model.dart';
import '../services/quran_metadata_service.dart';
import '../services/coran_service.dart';
import '../screens/surah_detail_screen.dart';

class VerseModal extends StatefulWidget {
  final Surah surah;
  final Verse verse;

  const VerseModal({super.key, required this.surah, required this.verse});

  @override
  State<VerseModal> createState() => _VerseModalState();
}

class _VerseModalState extends State<VerseModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<SimilarVerse> _similarVerses = [];
  List<SimilarVerse> _identicalVerses = [];
  List<SurahResume> _surahResumes = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMetadata();
    _loadSurahResumes();
  }

  Future<void> _loadSurahResumes() async {
    try {
      final resumes = await CoranService.instance.loadSurahResumes();
      if (mounted) {
        setState(() {
          _surahResumes = resumes;
        });
      }
    } catch (e) {
      print("Error loading surah resumes: $e");
    }
  }

  void _loadMetadata() {
    final service = QuranMetadataService.instance;
    setState(() {
      _similarVerses = service.getSimilarVerses(
        widget.surah.id,
        widget.verse.id,
      );
      _identicalVerses = service.getIdenticalVerses(
        widget.surah.id,
        widget.verse.id,
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 12),
          // Header
          Text(
            'Sourate ${widget.surah.translation} (${widget.surah.name}) : ${widget.verse.id}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: const [
              Tab(text: 'Lecture'),
              Tab(text: 'Tafsir'),
              Tab(text: 'Similitudes'),
            ],
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildReadingTab(theme),
                _buildTafsirTab(theme),
                _buildSimilaritiesTab(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              widget.verse.text,
              style: const TextStyle(
                fontFamily: 'UthmanicScriptHAFS',
                fontSize: 32,
                height: 1.8,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            "Traduction Française",
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.verse.translation,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.5,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTafsirTab(ThemeData theme) {
    // Si tafsir est défini, on l'utilise. Sinon, on utilise la traduction (selon retour utilisateur).
    final content =
        (widget.verse.tafsir != null && widget.verse.tafsir!.isNotEmpty)
        ? widget.verse.tafsir!
        : widget.verse.translation;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            content,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
          if (widget.verse.tafsir == null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                "(Affichage de la traduction comme Tafsir)",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSimilaritiesTab(ThemeData theme) {
    final hasSimilarities =
        _similarVerses.isNotEmpty || _identicalVerses.isNotEmpty;

    if (!hasSimilarities) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.link_off,
              size: 64,
              color: theme.colorScheme.outline.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              "Aucun verset similaire trouvé.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_identicalVerses.isNotEmpty) ...[
          _buildSectionTitle(
            theme,
            "Versets Identiques (${_identicalVerses.length})",
          ),
          ..._identicalVerses.map(
            (v) => _buildSimilarVerseTile(theme, v, true),
          ),
          const SizedBox(height: 24),
        ],
        if (_similarVerses.isNotEmpty) ...[
          _buildSectionTitle(
            theme,
            "Versets Similaires (${_similarVerses.length})",
          ),
          ..._similarVerses.map((v) => _buildSimilarVerseTile(theme, v, false)),
        ],
      ],
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSimilarVerseTile(
    ThemeData theme,
    SimilarVerse verse,
    bool isIdentical,
  ) {
    // Essayer de trouver les infos de la sourate
    SurahResume? surahInfo;
    if (_surahResumes.isNotEmpty) {
      try {
        surahInfo = _surahResumes.firstWhere((s) => s.id == verse.surahId);
      } catch (_) {}
    }

    final surahName = surahInfo?.transliteration ?? verse.surahName;

    return Card(
      elevation: 0,
      color: isIdentical
          ? theme.colorScheme.tertiaryContainer.withOpacity(0.2)
          : theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.1)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          Navigator.pop(context);
          if (surahInfo != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => SurahDetailScreen(
                  surahResume: surahInfo!,
                  initialVerseId: verse.verseId,
                ),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Sourate $surahName - Verset ${verse.verseId}",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
