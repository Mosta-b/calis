import '../repositories/timer_repository.dart';
import '../entities/timer.dart';

typedef GetTimerConfigUseCase = Future<TimerConfig> Function();

/// Returns the current timer values from the shared app settings.
Future<TimerConfig> getTimer(TimerRepository repository) async {
  final data = await repository.getTimer();
  return data.config;
}
