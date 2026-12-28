import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/formatters.dart';

/// In-app tutorial video for one exercise.
///
/// At first it shows the real video picture and a play button. The YouTube
/// player loads only after the user taps play, so lists stay light. The video
/// needs an internet connection and keeps playing inside Calis.
class ExerciseTutorialPlayer extends StatefulWidget {
  const ExerciseTutorialPlayer({
    super.key,
    required this.guide,
    this.autoPlay = false,
  });

  final ExerciseGuide guide;
  final bool autoPlay;

  @override
  State<ExerciseTutorialPlayer> createState() => _ExerciseTutorialPlayerState();
}

class _ExerciseTutorialPlayerState extends State<ExerciseTutorialPlayer> {
  YoutubePlayerController? _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) _createController();
  }

  void _createController() {
    _started = true;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.guide.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        playsInline: true,
      ),
    );
  }

  void _start() {
    if (_started) return;
    setState(_createController);
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    final controller = _controller;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: controller == null
              ? _Poster(guide: guide, onPlay: _start)
              : YoutubePlayer(
                  controller: controller,
                  aspectRatio: 16 / 9,
                  backgroundColor: Colors.black,
                  enableFullScreenOnVerticalDrag: false,
                ),
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.guide, required this.onPlay});

  final ExerciseGuide guide;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceHigher, Color(0xFF0E1117)],
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.ondemand_video_rounded,
        color: AppColors.orange,
        size: 48,
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            guide.thumbnailUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : fallback,
            errorBuilder: (_, _, _) => fallback,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x55000000),
                  Color(0x0A000000),
                  Color(0xAA000000),
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.orange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: AppColors.ink,
                size: 42,
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white24),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.smart_display_rounded,
                    size: 14,
                    color: AppColors.text,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'YOUTUBE TUTORIAL',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (guide.videoSeconds > 0)
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  formatClock(guide.videoSeconds),
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Row(
              children: [
                const Icon(
                  Icons.play_circle_outline_rounded,
                  size: 15,
                  color: AppColors.text,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Play tutorial · ${guide.videoAuthor}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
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
