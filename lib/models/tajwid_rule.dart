import 'package:flutter/material.dart';

/// Règles de tajwid (extensible). Couleurs pour une lecture respectueuse du mushaf.
enum TajwidRuleType {
  idgham('Idgham', Color(0xFF1565C0)),
  ikhfa('Ikhfa', Color(0xFF2E7D32)),
  iqlab('Iqlab', Color(0xFF6A1B9A)),
  qalqala('Qalqala', Color(0xFFC62828)),
  madd('Madd', Color(0xFFE65100));

  const TajwidRuleType(this.label, this.color);
  final String label;
  final Color color;
}

/// Un segment de texte auquel s'applique une règle de tajwid.
class TajwidSpan {
  final int start; // index dans le texte arabe
  final int end;
  final TajwidRuleType rule;

  const TajwidSpan({required this.start, required this.end, required this.rule});
}
