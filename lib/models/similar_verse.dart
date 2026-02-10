class SimilarVerse {
  final int surahId;
  final String surahName;
  final int verseId;
  final String text;
  final String translation;
  final String fullRef;

  const SimilarVerse({
    required this.surahId,
    required this.surahName,
    required this.verseId,
    required this.text,
    required this.translation,
    required this.fullRef,
  });

  factory SimilarVerse.fromJson(Map<String, dynamic> json) {
    return SimilarVerse(
      surahId: json['surah_id'] as int,
      surahName: json['surah_name'] as String,
      verseId: json['verse_id'] as int,
      text: json['text'] as String,
      translation: json['translation'] as String,
      fullRef: json['full_ref'] as String,
    );
  }
}
