import '../entities/timer.dart';

abstract class TimerRepository {
  Future<TimerData> getTimer();

  Future<void> saveConfig(TimerConfig config);
}
