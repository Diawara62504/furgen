import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/similar_verse.dart';

class QuranMetadataService {
  QuranMetadataService._();

  static final QuranMetadataService instance = QuranMetadataService._();

  // Cache: "surahId:verseId" -> List<SimilarVerse>
  final Map<String, List<SimilarVerse>> _identicalVersesCache = {};
  final Map<String, List<SimilarVerse>> _similarVersesCache = {};
  bool _isLoaded = false;

  Future<void> loadMetadata() async {
    if (_isLoaded) return;

    try {
      await _loadVersesFile(
        'assets/versetsIdentiques.json',
        _identicalVersesCache,
      );
      await _loadVersesFile(
        'assets/versetsSimilaire.json',
        _similarVersesCache,
      );

      _isLoaded = true;
      print("Quran Metadata loaded.");
    } catch (e) {
      print("Error loading Quran metadata: $e");
    }
  }

  Future<void> _loadVersesFile(
    String path,
    Map<String, List<SimilarVerse>> cache,
  ) async {
    final jsonString = await rootBundle.loadString(path);
    final List<dynamic> data = json.decode(jsonString);

    for (var group in data) {
      final List<dynamic> versesJson = group['versets'];
      final List<SimilarVerse> verses = versesJson
          .map((v) => SimilarVerse.fromJson(v))
          .toList();

      for (var verse in verses) {
        String key = "${verse.surahId}:${verse.verseId}";

        // Stocker tous les autres versets du groupe comme étant similaires/identiques à celui-ci
        List<SimilarVerse> related = verses
            .where(
              (v) =>
                  !(v.surahId == verse.surahId && v.verseId == verse.verseId),
            )
            .toList();

        if (related.isNotEmpty) {
          List<SimilarVerse> existing = cache[key] ?? [];
          existing.addAll(related);
          cache[key] = existing;
        }
      }
    }
  }

  List<SimilarVerse> getIdenticalVerses(int surahId, int verseId) {
    return _identicalVersesCache["$surahId:$verseId"] ?? [];
  }

  List<SimilarVerse> getSimilarVerses(int surahId, int verseId) {
    return _similarVersesCache["$surahId:$verseId"] ?? [];
  }
}
