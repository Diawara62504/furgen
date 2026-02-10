class Verse {
  final int id;
  final String text; // arabe
  final String translation; // français
  final String? tafsir; // explication

  const Verse({
    required this.id,
    required this.text,
    required this.translation,
    this.tafsir,
  });

  factory Verse.fromJson(Map<String, dynamic> json) {
    return Verse(
      id: json['id'] as int,
      text: json['text'] as String,
      translation: json['translation'] as String,
      tafsir: json['tafsir'] as String?,
    );
  }
}
