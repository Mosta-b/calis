import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_controller.dart';
import '../../theme/app_theme.dart';
import '../../utils/feedback.dart';
import '../../utils/formatters.dart';
import '../../widgets/count_stepper.dart';
import '../../widgets/section_header.dart';

enum _TimerPhase { idle, prepare, work, rest, done }

class _TimerPreset {
  const _TimerPreset(this.name, this.work, this.rest, this.rounds);

  final String name;
  final int work;
  final int rest;
  final int rounds;
}

const List<_TimerPreset> _presets = [
  _TimerPreset('Classic', 30, 15, 8),
  _TimerPreset('Tabata', 20, 10, 8),
  _TimerPreset('Power', 40, 20, 6),
  _TimerPreset('Sprint', 15, 45, 6),
];

/// Standalone interval timer with prepare, work, rest and rounds.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const int _prepareSeconds = 5;

  _TimerPhase _phase = _TimerPhase.idle;
  bool _paused = false;
  int _round = 1;
  int _remaining = 0;
  int _phaseTotal = 0;
  DateTime? _endsAt;
  int _pausedRemainingMs = 0;
  Timer? _ticker;

  int _work = 30;
  int _rest = 15;
  int _rounds = 8;
  bool _prefsLoaded = false;

  bool get _isActive =>
      _phase == _TimerPhase.prepare ||
      _phase == _TimerPhase.work ||
      _phase == _TimerPhase.rest;

  bool get _locked => _isActive;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefsLoaded) {
      _prefsLoaded = true;
      final settings = context.read<AppController>().settings;
      _work = settings.timerWork;
      _rest = settings.timerRest;
      _rounds = settings.timerRounds;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    unawaited(AppFeedback.wakeLock(false));
    super.dispose();
  }

  void _saveSettings() {
    final app = context.read<AppController>();
    unawaited(
      app.updateSettings(
        app.settings.copyWith(
          timerWork: _work,
          timerRest: _rest,
          timerRounds: _rounds,
        ),
      ),
    );
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), _onTick);
  }

  void _onTick(Timer timer) {
    if (!mounted) return;
    if (!_isActive) {
      timer.cancel();
      return;
    }
    if (_paused) return;
    final endsAt = _endsAt;
    if (endsAt == null) return;

    final remainingMs = endsAt.difference(DateTime.now()).inMilliseconds;
    if (remainingMs <= 0) {
      unawaited(AppFeedback.beep());
      switch (_phase) {
        case _TimerPhase.prepare:
          _enterWork();
        case _TimerPhase.work:
          _afterWork();
        case _TimerPhase.rest:
          _afterRest();
        case _TimerPhase.idle:
        case _TimerPhase.done:
          break;
      }
      return;
    }
    final seconds = (remainingMs / 1000).ceil();
    if (seconds != _remaining) {
      setState(() => _remaining = seconds);
    }
  }

  void _start() {
    if (_isActive) return;
    _round = 1;
    _enterPrepare();
  }

  void _enterPrepare() {
    _endsAt = DateTime.now().add(const Duration(seconds: _prepareSeconds));
    setState(() {
      _phase = _TimerPhase.prepare;
      _paused = false;
      _pausedRemainingMs = 0;
      _round = 1;
      _phaseTotal = _prepareSeconds;
      _remaining = _prepareSeconds;
    });
    unawaited(AppFeedback.wakeLock(true));
    unawaited(AppFeedback.beep());
    _startTicker();
  }

  void _enterWork() {
    _endsAt = DateTime.now().add(Duration(seconds: _work));
    setState(() {
      _phase = _TimerPhase.work;
      _paused = false;
      _pausedRemainingMs = 0;
      _phaseTotal = _work;
      _remaining = _work;
    });
    _startTicker();
  }

  void _afterWork() {
    if (_rest > 0) {
      _enterRest();
    } else {
      _afterRest();
    }
  }

  void _enterRest() {
    _endsAt = DateTime.now().add(Duration(seconds: _rest));
    setState(() {
      _phase = _TimerPhase.rest;
      _paused = false;
      _pausedRemainingMs = 0;
      _phaseTotal = _rest;
      _remaining = _rest;
    });
    _startTicker();
  }

  void _afterRest() {
    if (_round >= _rounds) {
      _complete();
      return;
    }
    _round++;
    _enterWork();
  }

  void _complete() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    _paused = false;
    _pausedRemainingMs = 0;
    setState(() {
      _phase = _TimerPhase.done;
      _remaining = 0;
      _phaseTotal = 0;
    });
    unawaited(AppFeedback.wakeLock(false));
    unawaited(AppFeedback.beep(times: 3));
  }

  void _skip() {
    if (!_isActive || _paused) return;
    unawaited(AppFeedback.lightTap());
    switch (_phase) {
      case _TimerPhase.prepare:
        _enterWork();
      case _TimerPhase.work:
        _afterWork();
      case _TimerPhase.rest:
        _afterRest();
      case _TimerPhase.idle:
      case _TimerPhase.done:
        break;
    }
  }

  void _togglePause() {
    if (!_isActive) return;
    unawaited(AppFeedback.lightTap());
    if (!_paused) {
      final endsAt = _endsAt;
      final remainingMs =
          endsAt?.difference(DateTime.now()).inMilliseconds ?? 0;
      _pausedRemainingMs = math.max(0, remainingMs);
      _remaining = (_pausedRemainingMs / 1000).ceil();
      _endsAt = null;
      _ticker?.cancel();
      _ticker = null;
      unawaited(AppFeedback.wakeLock(false));
      setState(() => _paused = true);
    } else {
      _endsAt = DateTime.now().add(
        Duration(milliseconds: math.max(1, _pausedRemainingMs)),
      );
      _pausedRemainingMs = 0;
      _paused = false;
      unawaited(AppFeedback.wakeLock(true));
      setState(() {});
      _startTicker();
    }
  }

  void _reset() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    _paused = false;
    _pausedRemainingMs = 0;
    setState(() {
      _phase = _TimerPhase.idle;
      _round = 1;
      _remaining = 0;
      _phaseTotal = 0;
    });
    unawaited(AppFeedback.wakeLock(false));
  }

  void _changeWork(int delta) {
    if (_locked) return;
    setState(() {
      if (_phase == _TimerPhase.done) _phase = _TimerPhase.idle;
      _work = math.max(5, math.min(600, _work + delta));
    });
    _saveSettings();
    unawaited(AppFeedback.lightTap());
  }

  void _changeRest(int delta) {
    if (_locked) return;
    setState(() {
      if (_phase == _TimerPhase.done) _phase = _TimerPhase.idle;
      _rest = math.max(0, math.min(600, _rest + delta));
    });
    _saveSettings();
    unawaited(AppFeedback.lightTap());
  }

  void _changeRounds(int delta) {
    if (_locked) return;
    setState(() {
      if (_phase == _TimerPhase.done) _phase = _TimerPhase.idle;
      _rounds = math.max(1, math.min(50, _rounds + delta));
    });
    _saveSettings();
    unawaited(AppFeedback.lightTap());
  }

  void _applyPreset(_TimerPreset preset) {
    if (_locked) return;
    setState(() {
      _phase = _TimerPhase.idle;
      _work = preset.work;
      _rest = preset.rest;
      _rounds = preset.rounds;
    });
    _saveSettings();
    unawaited(AppFeedback.lightTap());
  }

  Color get _accent {
    switch (_phase) {
      case _TimerPhase.idle:
        return AppColors.orange;
      case _TimerPhase.prepare:
        return AppColors.blue;
      case _TimerPhase.work:
        return AppColors.orange;
      case _TimerPhase.rest:
        return AppColors.lime;
      case _TimerPhase.done:
        return AppColors.lime;
    }
  }

  String get _phaseChipLabel {
    switch (_phase) {
      case _TimerPhase.idle:
        return 'READY';
      case _TimerPhase.prepare:
        return 'GET READY';
      case _TimerPhase.work:
        return 'WORK';
      case _TimerPhase.rest:
        return 'REST';
      case _TimerPhase.done:
        return 'DONE';
    }
  }

  String get _ringCaption {
    if (_phase == _TimerPhase.prepare) return _paused ? 'PAUSED' : 'GET READY';
    if (_paused) return 'PAUSED';
    switch (_phase) {
      case _TimerPhase.idle:
        return 'WORK';
      case _TimerPhase.prepare:
        return 'GET READY';
      case _TimerPhase.work:
        return 'WORK';
      case _TimerPhase.rest:
        return 'REST';
      case _TimerPhase.done:
        return 'COMPLETE';
    }
  }

  int get _ringSeconds {
    switch (_phase) {
      case _TimerPhase.idle:
        return _work;
      case _TimerPhase.prepare:
      case _TimerPhase.work:
      case _TimerPhase.rest:
        return _remaining;
      case _TimerPhase.done:
        return 0;
    }
  }

  double get _ringFraction {
    if (_phase == _TimerPhase.idle || _phase == _TimerPhase.done) return 1.0;
    if (_phaseTotal <= 0) return 0.0;
    return (_remaining / _phaseTotal).clamp(0.0, 1.0).toDouble();
  }

  String get _roundLabel {
    if (_phase == _TimerPhase.idle) {
      return '$_rounds ROUNDS · ${_rest == 0 ? 'NO REST' : '${_rest}S REST'}';
    }
    if (_phase == _TimerPhase.done) return '$_rounds ROUNDS COMPLETE';
    return 'ROUND $_round OF $_rounds';
  }

  int get _totalSeconds =>
      _prepareSeconds + _rounds * _work + math.max(0, _rounds - 1) * _rest;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = _accent;
    final totalMinutes = (_totalSeconds / 60).ceil();

    return SafeArea(
      bottom: false,
      child: ListView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
        children: [
          Text(
            'INTERVAL TIMER',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.orange,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Push. Rest.\nRepeat.',
            style: textTheme.displayLarge?.copyWith(fontSize: 48),
          ),
          const SizedBox(height: 12),
          Text(
            'Set your work, rest and rounds. Calis keeps time and tells you when to switch.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.surfaceHigh, AppColors.surface],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.stroke.withValues(alpha: 0.85),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.42),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _phaseChipLabel,
                            style: TextStyle(
                              color: accent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _roundLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        letterSpacing: 1.0,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Semantics(
                  label: _phase == _TimerPhase.done
                      ? 'Timer complete'
                      : 'Timer ${formatClock(_ringSeconds)}',
                  child: SizedBox(
                    width: 244,
                    height: 244,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: _ringFraction,
                            strokeWidth: 13,
                            strokeCap: StrokeCap.round,
                            backgroundColor: AppColors.stroke,
                            color: accent,
                          ),
                        ),
                        if (_phase == _TimerPhase.done)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                color: AppColors.lime,
                                size: 66,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'COMPLETE',
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatClock(_ringSeconds),
                                style: TextStyle(
                                  fontFamily: 'BarlowCondensed',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 68,
                                  height: 1.0,
                                  letterSpacing: 0.5,
                                  color: _paused
                                      ? AppColors.muted
                                      : AppColors.text,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _ringCaption,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                  color: _paused ? AppColors.muted : accent,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (_phase == _TimerPhase.idle)
                  FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.play_arrow_rounded, size: 27),
                    label: const Text('Start timer'),
                  )
                else if (_phase == _TimerPhase.done)
                  FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.replay_rounded, size: 24),
                    label: const Text('Start again'),
                  )
                else if (_paused)
                  FilledButton.icon(
                    onPressed: _togglePause,
                    icon: const Icon(Icons.play_arrow_rounded, size: 26),
                    label: const Text('Resume'),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _togglePause,
                          icon: const Icon(Icons.pause_rounded, size: 21),
                          label: const Text('Pause'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _skip,
                          icon: const Icon(Icons.skip_next_rounded, size: 22),
                          label: const Text('Skip'),
                        ),
                      ),
                    ],
                  ),
                if (_phase != _TimerPhase.idle) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton.icon(
                      onPressed: _reset,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                      ),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset timer'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 26),
          const SectionHeader(title: 'Build your interval'),
          const SizedBox(height: 4),
          Text(
            'Choose a preset or set each value. Your changes are saved.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          IgnorePointer(
            ignoring: _locked,
            child: Opacity(
              opacity: _locked ? 0.55 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        for (final preset in _presets) ...[
                          _PresetPill(
                            preset: preset,
                            selected:
                                _work == preset.work &&
                                _rest == preset.rest &&
                                _rounds == preset.rounds &&
                                _phase != _TimerPhase.done,
                            onTap: () => _applyPreset(preset),
                          ),
                          if (preset != _presets.last) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  CountStepper(
                    label: 'Work',
                    valueText: formatClock(_work),
                    onDecrease: _work > 5 ? () => _changeWork(-5) : null,
                    onIncrease: _work < 600 ? () => _changeWork(5) : null,
                  ),
                  const SizedBox(height: 10),
                  CountStepper(
                    label: 'Rest',
                    valueText: _rest == 0 ? 'No rest' : formatClock(_rest),
                    onDecrease: _rest > 0 ? () => _changeRest(-5) : null,
                    onIncrease: _rest < 600 ? () => _changeRest(5) : null,
                  ),
                  const SizedBox(height: 10),
                  CountStepper(
                    label: 'Rounds',
                    valueText: '$_rounds',
                    onDecrease: _rounds > 1 ? () => _changeRounds(-1) : null,
                    onIncrease: _rounds < 50 ? () => _changeRounds(1) : null,
                  ),
                ],
              ),
            ),
          ),
          if (_locked) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Reset the timer to change these values.',
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.stroke.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Full session: about $totalMinutes min with a 5 second get-ready count.',
                    style: textTheme.bodySmall?.copyWith(color: AppColors.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetPill extends StatelessWidget {
  const _PresetPill({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final _TimerPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${preset.name} preset, ${preset.work} seconds work, ${preset.rest} seconds rest, ${preset.rounds} rounds',
      child: Material(
        color: selected ? AppColors.orange : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.orange : AppColors.stroke,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preset.name,
                  style: TextStyle(
                    color: selected ? AppColors.ink : AppColors.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${preset.work}s / ${preset.rest}s · ${preset.rounds} rounds',
                  style: TextStyle(
                    color: selected
                        ? AppColors.ink.withValues(alpha: 0.72)
                        : AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
