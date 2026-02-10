class TajwidAnnotation {
  final int start;
  final int end;
  final String rule;

  const TajwidAnnotation({
    required this.start,
    required this.end,
    required this.rule,
  });

  factory TajwidAnnotation.fromJson(Map<String, dynamic> json) {
    return TajwidAnnotation(
      start: json['start'] as int,
      end: json['end'] as int,
      rule: json['rule'] as String,
    );
  }
}
