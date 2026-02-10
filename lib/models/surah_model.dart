import 'verse_model.dart';

/// Modèle pour une sourate complète (infos + liste de versets depuis sourate.json).
class Surah {
  final int id;
  final String name; // arabe
  final String transliteration;
  final String translation; // français
  final String type; // meccan / medinan
  final int totalVerses;
  final List<Verse> verses;

  const Surah({
    required this.id,
    required this.name,
    required this.transliteration,
    required this.translation,
    required this.type,
    required this.totalVerses,
    required this.verses,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    final versesJson = json['verses'] as List<dynamic>? ?? [];

    return Surah(
      id: json['id'] as int,
      name: json['name'] as String,
      transliteration: json['transliteration'] as String,
      translation: json['translation'] as String,
      type: json['type'] as String,
      totalVerses: json['total_verses'] as int,
      verses: versesJson
          .map((v) => Verse.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  bool get isMeccan => type.toLowerCase() == 'meccan';

  String get typeLabel => isMeccan ? 'Mecquoise' : 'Médinoise';
}
