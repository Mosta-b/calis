import 'package:calis/src/settings/domain/entities/settings.dart';

/// JSON mapping for [AppSettings]. Unsafe values fall back to safe limits.
class SettingsModel {
  const SettingsModel({
    required this.weeklyGoal,
    required this.timerWork,
    required this.timerRest,
    required this.timerRounds,
  });

  final int weeklyGoal;
  final int timerWork;
  final int timerRest;
  final int timerRounds;

  factory SettingsModel.fromEntity(AppSettings settings) {
    return SettingsModel(
      weeklyGoal: settings.weeklyGoal,
      timerWork: settings.timerWork,
      timerRest: settings.timerRest,
      timerRounds: settings.timerRounds,
    );
  }

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    int read(String key, int fallback, int min, int max) {
      final value = (json[key] as num?)?.toInt() ?? fallback;
      return value.clamp(min, max);
    }

    return SettingsModel(
      weeklyGoal: read('weeklyGoal', 4, 1, 14),
      timerWork: read('timerWork', 30, 5, 600),
      timerRest: read('timerRest', 15, 0, 600),
      timerRounds: read('timerRounds', 8, 1, 50),
    );
  }

  AppSettings toEntity() {
    return AppSettings(
      weeklyGoal: weeklyGoal,
      timerWork: timerWork,
      timerRest: timerRest,
      timerRounds: timerRounds,
    );
  }

  Map<String, dynamic> toJson() => {
    'weeklyGoal': weeklyGoal,
    'timerWork': timerWork,
    'timerRest': timerRest,
    'timerRounds': timerRounds,
  };
}
