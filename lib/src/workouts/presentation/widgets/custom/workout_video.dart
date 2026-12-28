import 'dart:io';

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_cover.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

/// In-app video player for a workout's demo clip.
///
/// The clip is bundled for ready plans or stored privately for custom plans.
/// It starts from the workout picture and loops while the user watches.
class WorkoutVideo extends StatefulWidget {
  const WorkoutVideo({super.key, required this.workout, this.autoPlay = false});

  final Workout workout;
  final bool autoPlay;

  @override
  State<WorkoutVideo> createState() => _WorkoutVideoState();
}

class _WorkoutVideoState extends State<WorkoutVideo> {
  VideoPlayerController? _controller;
  bool _started = false;
  bool _initialized = false;
  bool _showPoster = true;
  bool _error = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _initController();
    }
  }

  Future<void> _initController() async {
    final storage = context.read<StorageService>();
    final workout = widget.workout;

    VideoPlayerController? controller;
    try {
      if (workout.videoAsset != null) {
        controller = VideoPlayerController.asset(workout.videoAsset!);
      } else if (workout.videoFile != null) {
        final path = storage.resolveMediaPath(workout.videoFile!);
        controller = VideoPlayerController.file(File(path));
      } else {
        if (mounted) setState(() => _error = true);
        return;
      }

      _controller = controller;
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      controller.addListener(_onControllerChanged);
      setState(() {
        _initialized = true;
        _showPoster = !widget.autoPlay;
      });
      if (widget.autoPlay) {
        await controller.play();
      }
    } catch (_) {
      if (!mounted) return;
      final failed = controller;
      if (identical(_controller, failed)) _controller = null;
      try {
        failed?.removeListener(_onControllerChanged);
        await failed?.dispose();
      } catch (_) {
        // Ignore cleanup errors from a failed player.
      }
      if (mounted) setState(() => _error = true);
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller == null || !_initialized) return;
    try {
      if (controller.value.isPlaying) {
        await controller.pause();
      } else {
        if (_showPoster) _showPoster = false;
        final value = controller.value;
        if (value.duration > Duration.zero &&
            value.position >=
                value.duration - const Duration(milliseconds: 300)) {
          await controller.seekTo(Duration.zero);
        }
        await controller.play();
      }
    } catch (_) {
      // Keep the last visible frame if playback cannot continue.
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_onControllerChanged);
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final ready = _initialized && controller != null && !_error;
    final playing = ready && controller.value.isPlaying;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The visual layer. Tapping it toggles playback.
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: ready ? _togglePlay : null,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (ready && !_showPoster)
                      Center(
                        child: AspectRatio(
                          aspectRatio: controller.value.aspectRatio == 0
                              ? 16 / 9
                              : controller.value.aspectRatio,
                          child: VideoPlayer(controller),
                        ),
                      )
                    else
                      WorkoutCover(workout: widget.workout, fit: BoxFit.cover),
                    if (_showPoster || !ready)
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x22000000),
                              Color(0x11000000),
                              Color(0xAA000000),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Big play button on the poster or while paused.
              if (ready && !playing)
                Center(child: _PosterPlayButton(onPressed: _togglePlay)),
              if (!ready && !_error)
                const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.text,
                    ),
                  ),
                ),

              // Status pill while loading or when playback fails.
              if (!ready)
                Positioned(
                  left: 14,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _error
                              ? Icons.error_outline_rounded
                              : Icons.movie_creation_outlined,
                          size: 15,
                          color: AppColors.text,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          _error ? 'Video unavailable' : 'Loading video…',
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Scrubber and play control.
              if (ready)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _VideoControls(
                    controller: controller,
                    playing: playing,
                    onTogglePlay: _togglePlay,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterPlayButton extends StatelessWidget {
  const _PosterPlayButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.orange,
      shape: const CircleBorder(),
      elevation: 6,
      shadowColor: Colors.black,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 72,
          height: 72,
          child: Icon(Icons.play_arrow_rounded, color: AppColors.ink, size: 42),
        ),
      ),
    );
  }
}

class _VideoControls extends StatelessWidget {
  const _VideoControls({
    required this.controller,
    required this.playing,
    required this.onTogglePlay,
  });

  final VideoPlayerController controller;
  final bool playing;
  final VoidCallback onTogglePlay;

  @override
  Widget build(BuildContext context) {
    final duration = controller.value.duration;
    final position = controller.value.position;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xE6000000)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 22, 14, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              padding: EdgeInsets.zero,
              colors: VideoProgressColors(
                playedColor: AppColors.orange,
                bufferedColor: Colors.white30,
                backgroundColor: Colors.white24,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                IconButton(
                  onPressed: onTogglePlay,
                  tooltip: playing ? 'Pause video' : 'Play video',
                  icon: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: AppColors.text,
                    size: 26,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${formatClock(position.inSeconds)} / ${formatClock(duration.inSeconds)}',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.loop_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                const Text(
                  'LOOP',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
