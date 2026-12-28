/// One body check-in for a single calendar day.
///
/// At least one of [weightKg] and [bodyFatPercent] is set. A day has one entry;
/// logging again on the same day replaces it.
class BodyMetric {
  BodyMetric({
    required this.id,
    required DateTime date,
    this.weightKg,
    this.bodyFatPercent,
  }) : date = DateTime(date.year, date.month, date.day);

  final String id;

  /// Local calendar day at midnight.
  final DateTime date;
  final double? weightKg;
  final double? bodyFatPercent;

  bool get hasWeight => weightKg != null;
  bool get hasFat => bodyFatPercent != null;

  bool isOn(DateTime day) =>
      date.year == day.year && date.month == day.month && date.day == day.day;

  BodyMetric copyWith({
    String? id,
    DateTime? date,
    double? weightKg,
    double? bodyFatPercent,
  }) {
    return BodyMetric(
      id: id ?? this.id,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
    );
  }

  factory BodyMetric.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] as String?;
    final parsed = rawDate == null ? null : DateTime.tryParse(rawDate);
    return BodyMetric(
      id: json['id'] as String? ?? '',
      date:
          parsed ??
          DateTime.fromMillisecondsSinceEpoch(
            (json['dateMillis'] as num?)?.toInt() ?? 0,
          ),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date':
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    'weightKg': weightKg,
    'bodyFatPercent': bodyFatPercent,
  };
}
