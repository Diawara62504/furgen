/// Modèle pour une sourate dans la liste (résumé depuis resumeCoran.json).
class SurahResume {
  final int id;
  final String name; // arabe
  final String transliteration;
  final String translation; // français
  final String type; // "meccan" ou "medinan"
  final int totalVerses;

  const SurahResume({
    required this.id,
    required this.name,
    required this.transliteration,
    required this.translation,
    required this.type,
    required this.totalVerses,
  });

  factory SurahResume.fromJson(Map<String, dynamic> json) {
    return SurahResume(
      id: json['id'] as int,
      name: json['name'] as String,
      transliteration: json['transliteration'] as String,
      translation: json['translation'] as String,
      type: json['type'] as String,
      totalVerses: json['total_verses'] as int,
    );
  }

  bool get isMeccan => type.toLowerCase() == 'meccan';

  String get typeLabel => isMeccan ? 'Mecquoise' : 'Médinoise';
}
