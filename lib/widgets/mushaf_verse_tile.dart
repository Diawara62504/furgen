import 'package:flutter/material.dart';

import '../models/surah_model.dart';
import '../models/verse_model.dart';
import '../services/mushaf_typography.dart';
import '../services/tajweed_service.dart';

/// Tuile mushaf : uniquement texte arabe + numéro de verset (cercle).
/// Pas de traduction. RTL, centré, justification élégante.
/// Optionnel : couleurs tajwid.
class MushafVerseTile extends StatelessWidget {
  final Verse verse;
  final Surah surah;
  final String fontId;
  final double fontSize;
  final bool tajwidEnabled;
  final VoidCallback onTap; // Add onTap callback if not present or check logic

  const MushafVerseTile({
    super.key,
    required this.verse,
    required this.surah,
    this.fontId = 'amiri_quran',
    this.fontSize = 22,
    this.tajwidEnabled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ... logic ...
    // Note: I am rewriting build to match logic

    // Base style
    // Base style via MushafTypography
    final baseStyle = MushafTypography.arabicStyle(
      fontId: fontId,
      fontSize: fontSize,
      color: Colors
          .black, // Default color, will be overridden by rich text if needed or context
    ).copyWith(height: 1.8);

    if (!tajwidEnabled) {
      return Text(
        verse.text,
        textAlign: TextAlign.justify,
        style: baseStyle,
        textDirection: TextDirection.rtl,
      );
    }

    final annotations = TajweedService.instance.getAnnotations(
      surah.id,
      verse.id,
    );

    if (annotations.isEmpty) {
      return Text(
        verse.text,
        textAlign: TextAlign.justify,
        style: baseStyle,
        textDirection: TextDirection.rtl,
      );
    }

    // Build RichText
    List<InlineSpan> richSpans = [];
    int currentIndex = 0;

    for (var annotation in annotations) {
      if (annotation.start > currentIndex) {
        if (currentIndex < verse.text.length) {
          int endSafe = annotation.start > verse.text.length
              ? verse.text.length
              : annotation.start;
          richSpans.add(
            TextSpan(
              text: verse.text.substring(currentIndex, endSafe),
              style: baseStyle,
            ),
          );
        }
      }

      if (annotation.end > verse.text.length) break;

      richSpans.add(
        TextSpan(
          text: verse.text.substring(annotation.start, annotation.end),
          style: baseStyle.copyWith(
            color: TajweedService.instance.getColorForRule(annotation.rule),
          ),
        ),
      );

      currentIndex = annotation.end;
    }

    if (currentIndex < verse.text.length) {
      richSpans.add(
        TextSpan(text: verse.text.substring(currentIndex), style: baseStyle),
      );
    }

    return RichText(
      text: TextSpan(children: richSpans),
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
    );
  }
}
