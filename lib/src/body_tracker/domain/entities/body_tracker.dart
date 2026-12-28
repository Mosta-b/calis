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
}
