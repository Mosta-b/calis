import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';

/// JSON mapping for a [BodyMetric] check-in.
class BodyTrackerModel {
  const BodyTrackerModel({
    required this.id,
    required this.date,
    this.weightKg,
    this.bodyFatPercent,
  });

  final String id;
  final DateTime date;
  final double? weightKg;
  final double? bodyFatPercent;

  factory BodyTrackerModel.fromEntity(BodyMetric metric) {
    return BodyTrackerModel(
      id: metric.id,
      date: metric.date,
      weightKg: metric.weightKg,
      bodyFatPercent: metric.bodyFatPercent,
    );
  }

  factory BodyTrackerModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] as String?;
    final parsed = rawDate == null ? null : DateTime.tryParse(rawDate);
    return BodyTrackerModel(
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

  BodyMetric toEntity() {
    return BodyMetric(
      id: id,
      date: date,
      weightKg: weightKg,
      bodyFatPercent: bodyFatPercent,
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
