import 'package:material_ui/material_ui.dart';

import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/core/config/app_theme.dart';

/// Real tutorial picture for one exercise. The picture is the YouTube
/// thumbnail of the same tutorial that plays inside Calis.
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({
    super.key,
    required this.guide,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.showPlay = false,
  });

  final ExerciseGuide guide;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool showPlay;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceHigher, AppColors.surfaceHigh],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        guide.isCustom
            ? Icons.fitness_center_rounded
            : Icons.ondemand_video_rounded,
        color: AppColors.orange,
        size: 28,
      ),
    );

    if (guide.videoId.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(width: width, height: height, child: fallback),
      );
    }

    final media = Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          guide.thumbnailUrl,
          width: width,
          height: height,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : fallback,
          errorBuilder: (_, _, _) => fallback,
        ),
        if (showPlay)
          Positioned(
            right: 5,
            bottom: 5,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.72),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: AppColors.text,
                size: 18,
              ),
            ),
          ),
      ],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: media),
    );
  }
}
