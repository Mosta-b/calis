import '../repositories/timer_repository.dart';
import '../entities/timer.dart';

typedef SaveTimerConfigUseCase = Future<void> Function(TimerConfig config);

/// Writes timer values into the shared app settings.
Future<void> saveTimer(TimerRepository repository, TimerConfig config) async {
  return repository.saveConfig(config);
}
