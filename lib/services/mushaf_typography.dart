import 'package:flutter/material.dart';

import '../models/mushaf_font.dart';

/// Centralise le style du texte arabe (mushaf) selon la police choisie.
/// Extensible : ajouter une police = ajouter un case et éventuellement une font asset.
class MushafTypography {
  MushafTypography._();

  /// Retourne le [TextStyle] pour le texte arabe (taille de base × scale).
  static TextStyle arabicStyle({
    required String fontId,
    required double fontSize,
    Color color = Colors.black87,
  }) {
    // Hauteur de ligne généreuse pour éviter le chevauchement des diacritiques/tajwid
    final base = TextStyle(
      fontSize: fontSize,
      color: color,
      height: 2.2,
      letterSpacing: 0.0, // Strictement contrôlé
    );

    switch (MushafFontId.fromId(fontId) ?? MushafFontId.amiriQuran) {
      case MushafFontId.uthmani:
      case MushafFontId.hafsMushaf:
        return base.copyWith(
          fontFamily: 'UthmanicScriptHAFS',
          fontSize: fontSize,
        );
      case MushafFontId.amiriQuran:
        return base.copyWith(fontFamily: 'AmiriQuran', fontSize: fontSize);
      case MushafFontId.scheherazade:
        return base.copyWith(
          fontFamily: 'Scheherazade', // System/Fallback
          fontSize: fontSize,
        );
    }
  }
}
