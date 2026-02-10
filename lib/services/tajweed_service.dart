import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tajwid_annotation.dart';
import 'mushaf_typography.dart';

class TajweedService {
  TajweedService._();

  static final TajweedService instance = TajweedService._();

  // Cache: "surahId:ayahId" -> List<TajwidAnnotation>
  final Map<String, List<TajwidAnnotation>> _annotationsCache = {};
  bool _isLoaded = false;

  // Couleurs des règles de Tajwid
  static const Map<String, Color> ruleColors = {
    // Hamzat Wasl (souvent gris ou ignoré)
    'hamzat_wasl': Colors.grey,
    // Lam Shamsiyyah (gris car non prononcé)
    'lam_shamsiyyah': Colors.grey,
    // Silent (lettres muettes)
    'silent': Colors.grey,

    // Ghunnah (Nasalisation - Vert)
    'ghunnah': Color(0xFF4CAF50), // Green
    'idghaam_ghunnah': Color(0xFF4CAF50),
    'idghaam_no_ghunnah': Color(
      0xFF4CAF50,
    ), // Parfois gris, mais souvent vert pour signaler
    'idghaam_shafawi': Color(0xFF4CAF50),
    'ikhfa': Color(0xFF4CAF50),
    'ikhfa_shafawi': Color(0xFF4CAF50),
    'iqlab': Color(0xFF4CAF50),

    // Qalqalah (Rebondy - Bleu)
    'qalqalah': Color(0xFF2196F3), // Blue
    // Madd (Allongement - Rouge)
    'madd_2': Color(0xFFF44336), // Red
    'madd_246': Color(0xFFF44336),
    'madd_4': Color(0xFFF44336),
    'madd_6': Color(0xFFF44336),
    'madd_munfasil': Color(0xFFF44336),
    'madd_muttasil': Color(0xFFF44336),
    'madd_lazim': Color(0xFFF44336),
  };

  /// Charge les données depuis le JSON si ce n'est pas déjà fait.
  Future<void> loadTajweedData() async {
    if (_isLoaded) return;

    try {
      final jsonString = await rootBundle.loadString(
        'assets/tajweed_data.json',
      );
      final List<dynamic> data = json.decode(jsonString);

      for (var item in data) {
        final surah = item['surah'] as int;
        final ayah = item['ayah'] as int;
        final annotationsJson = item['annotations'] as List<dynamic>;

        final annotations = annotationsJson
            .map((a) => TajwidAnnotation.fromJson(a))
            .toList();

        _annotationsCache["$surah:$ayah"] = annotations;
      }

      _isLoaded = true;
      debugPrint(
        "Tajweed data loaded: ${_annotationsCache.length} verses processed.",
      );
    } catch (e) {
      debugPrint("Error loading Tajweed data: $e");
    }
  }

  /// Récupère les annotations pour un verset spécifique.
  List<TajwidAnnotation> getAnnotations(int surahId, int verseId) {
    if (!_isLoaded) {
      debugPrint("Warning: Tajweed data not loaded yet.");
      return [];
    }
    return _annotationsCache["$surahId:$verseId"] ?? [];
  }

  /// Génère un TextSpan avec les couleurs du Tajwid.
  TextSpan getTajweedTextSpan({
    required String text,
    required int surahId,
    required int verseId,
    required double fontSize,
    required String fontId,
  }) {
    final annotations = getAnnotations(surahId, verseId);

    final baseStyle = MushafTypography.arabicStyle(
      fontId: fontId,
      fontSize: fontSize,
      color: Colors.black, // Le texte sacré est noir par défaut
    );

    if (annotations.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }

    List<InlineSpan> spans = [];
    int currentIndex = 0;

    for (var annotation in annotations) {
      if (annotation.start > currentIndex) {
        if (currentIndex < text.length) {
          int endSafe = annotation.start > text.length
              ? text.length
              : annotation.start;
          spans.add(
            TextSpan(
              text: text.substring(currentIndex, endSafe),
              style: baseStyle,
            ),
          );
        }
      }

      if (annotation.end > text.length) break;

      Color color = ruleColors[annotation.rule] ?? Colors.black;

      spans.add(
        TextSpan(
          text: text.substring(annotation.start, annotation.end),
          style: baseStyle.copyWith(color: color),
        ),
      );

      currentIndex = annotation.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(text: text.substring(currentIndex), style: baseStyle));
    }

    return TextSpan(children: spans);
  }

  /// Helper pour obtenir la couleur d'une règle (utile pour les légendes)
  Color getColorForRule(String rule) {
    return ruleColors[rule] ?? Colors.black;
  }
}
