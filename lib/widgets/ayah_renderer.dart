import 'package:flutter/material.dart';
import '../models/verse_model.dart';
import '../services/mushaf_typography.dart';
import '../services/tajweed_service.dart';

class AyahRenderer extends StatelessWidget {
  final Verse verse;
  final double fontSize;
  final String fontId;
  final bool isTajwidEnabled;
  final VoidCallback? onTap;

  const AyahRenderer({
    super.key,
    required this.verse,
    this.fontSize = 24.0,
    required this.fontId,
    this.isTajwidEnabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Symbole de fin de verset (Unicode : \u06DD ou simple ornement)
    // On utilise ici un format simple : (N°)
    final ayahEndSymbol = ' \u06DD${_toArabicDigits(verse.id)} ';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        width: double.infinity,
        child: RichText(
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            children: [
              _buildAyahText(context),
              TextSpan(
                text: ayahEndSymbol,
                style: MushafTypography.arabicStyle(
                  fontId: fontId,
                  fontSize: fontSize * 0.8,
                  color: Colors.brown.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InlineSpan _buildAyahText(BuildContext context) {
    if (isTajwidEnabled) {
      return TajweedService.instance.getTajweedTextSpan(
        text: verse.text,
        surahId:
            1, // Devra être dynamique si besoin, mais le service gère par ID global ou surah:ayah
        verseId: verse.id,
        fontSize: fontSize,
        fontId: fontId,
      );
    } else {
      return TextSpan(
        text: verse.text,
        style: MushafTypography.arabicStyle(fontId: fontId, fontSize: fontSize),
      );
    }
  }

  String _toArabicDigits(int n) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((e) => digits[int.parse(e)]).join('');
  }
}
