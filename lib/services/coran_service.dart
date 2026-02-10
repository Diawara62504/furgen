import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/surah_resume_model.dart';
import '../models/surah_model.dart';

/// Service centralisé pour le chargement des données du Coran à partir des assets JSON.
class CoranService {
  CoranService._();

  static final CoranService instance = CoranService._();

  /// Charge la liste des 114 sourates (résumé) depuis assets/resumeCoran.json.
  Future<List<SurahResume>> loadSurahResumes() async {
    try {
      final raw = await rootBundle.loadString('assets/resumeCoran.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final surahs = decoded['surahs'] as List<dynamic>? ?? [];

      final result = surahs
          .map((e) => SurahResume.fromJson(e as Map<String, dynamic>))
          .toList();

      result.sort((a, b) => a.id.compareTo(b.id));
      return result;
    } catch (e, stack) {
      debugPrint('Erreur lors du chargement de resumeCoran.json: $e');
      debugPrint('$stack');
      rethrow;
    }
  }

  /// Charge la sourate complète depuis assets/sourate.json (clé surah1, surah2, ...).
  Future<Surah> loadSurahById(int id) async {
    try {
      final raw = await rootBundle.loadString('assets/sourate.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;

      for (final value in decoded.values) {
        if (value is Map<String, dynamic>) {
          if (value['id'] == id) {
            return Surah.fromJson(value);
          }
        }
      }

      throw Exception('Sourate avec id=$id introuvable dans sourate.json');
    } catch (e, stack) {
      debugPrint('Erreur lors du chargement de sourate.json: $e');
      debugPrint('$stack');
      rethrow;
    }
  }
}
