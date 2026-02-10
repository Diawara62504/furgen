/// Identifiants des polices arabes type mushaf (extensible).
enum MushafFontId {
  uthmani('uthmani', 'Uthmani'),
  amiriQuran('amiri_quran', 'Amiri Quran'),
  scheherazade('scheherazade', 'Scheherazade'),
  hafsMushaf('hafs_mushaf', 'Hafs Mushaf');

  const MushafFontId(this.id, this.displayName);
  final String id;
  final String displayName;

  static MushafFontId? fromId(String id) {
    for (final f in MushafFontId.values) {
      if (f.id == id) return f;
    }
    return null;
  }
}
