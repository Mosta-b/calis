import 'package:flutter/foundation.dart';

import '../models/workout.dart';

/// One real movement in the Calis exercise library.
///
/// Each guide has a list of main muscles, extra muscles, short form cues and a
/// real YouTube tutorial. Pictures come from the tutorial thumbnail, so the
/// picture always matches the video.
@immutable
class ExerciseGuide {
  const ExerciseGuide({
    required this.id,
    required this.name,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    required this.equipment,
    required this.cues,
    required this.videoId,
    required this.videoTitle,
    required this.videoAuthor,
    required this.videoSeconds,
    this.aliases = const [],
  });

  final String id;
  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String equipment;
  final List<String> cues;

  /// The YouTube video ID. The tutorial plays in an embedded player inside
  /// Calis. The thumbnail comes from the same video.
  final String videoId;
  final String videoTitle;
  final String videoAuthor;
  final int videoSeconds;

  /// Other names people use for this movement.
  final List<String> aliases;

  String get thumbnailUrl => 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
  String get watchUrl => 'https://www.youtube.com/watch?v=$videoId';

  String get defaultCue => cues.isEmpty ? '' : cues.first;

  List<String> get allMuscles => [...primaryMuscles, ...secondaryMuscles];

  bool hasMuscle(String filterId) {
    final muscles = allMuscles;
    if (filterId == 'all') return true;
    if (filterId != 'full-body' && muscles.contains('Full body')) return true;
    final filter = kMuscleFilters.firstWhere(
      (item) => item.id == filterId,
      orElse: () => kMuscleFilters.first,
    );
    return muscles.any(filter.muscles.contains);
  }
}

@immutable
class MuscleFilter {
  const MuscleFilter(this.id, this.label, this.muscles);

  final String id;
  final String label;
  final Set<String> muscles;
}

const List<MuscleFilter> kMuscleFilters = [
  MuscleFilter('all', 'All', {}),
  MuscleFilter('chest', 'Chest', {'Chest'}),
  MuscleFilter('back', 'Back', {'Lats', 'Upper back', 'Lower back'}),
  MuscleFilter('shoulders', 'Shoulders', {'Shoulders'}),
  MuscleFilter('arms', 'Arms', {'Biceps', 'Triceps'}),
  MuscleFilter('core', 'Core', {'Abs', 'Obliques', 'Hip flexors'}),
  MuscleFilter('glutes', 'Glutes', {'Glutes'}),
  MuscleFilter('legs', 'Legs', {
    'Quads',
    'Hamstrings',
    'Calves',
    'Hip flexors',
  }),
  MuscleFilter('full-body', 'Full body', {'Full body'}),
];

class ExerciseLibrary {
  ExerciseLibrary._();

  static List<ExerciseGuide> get all => kExerciseGuides;

  static final Map<String, ExerciseGuide> _byId = {
    for (final guide in kExerciseGuides) guide.id: guide,
  };

  static final Map<String, ExerciseGuide> _byName = {
    for (final guide in kExerciseGuides) ...{
      _normalize(guide.name): guide,
      for (final alias in guide.aliases) _normalize(alias): guide,
    },
  };

  static ExerciseGuide? byId(String id) => _byId[id];

  static ExerciseGuide? byName(String name) => _byName[_normalize(name)];

  /// Find the library entry for an exercise. Old saved workouts have no
  /// library id, so their name is checked as a fallback.
  static ExerciseGuide? guideFor(Exercise exercise) {
    final id = exercise.libraryId;
    if (id != null) {
      final guide = _byId[id];
      if (guide != null) return guide;
    }
    return _byName[_normalize(exercise.name)];
  }

  static ExerciseGuide? guideForWorkout(Workout workout) {
    for (final exercise in workout.exercises) {
      final guide = guideFor(exercise);
      if (guide != null) return guide;
    }
    return null;
  }

  static List<ExerciseGuide> search({
    String query = '',
    String filterId = 'all',
  }) {
    final needle = _normalize(query);
    return kExerciseGuides
        .where((guide) {
          if (!guide.hasMuscle(filterId)) return false;
          if (needle.isEmpty) return true;
          final haystack = [
            guide.name,
            ...guide.aliases,
            ...guide.allMuscles,
            guide.equipment,
          ].map(_normalize).join('|');
          return haystack.contains(needle);
        })
        .toList(growable: false);
  }

  static String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}

const List<ExerciseGuide> kExerciseGuides = [
  ExerciseGuide(
    id: 'incline-push-up',
    name: 'Incline Push-Up',
    primaryMuscles: ['Chest'],
    secondaryMuscles: ['Triceps', 'Shoulders', 'Abs'],
    equipment: 'Bench or low bar',
    cues: [
      'Hands on a bench or bar. Body in one straight line.',
      'Lower your chest to the edge, then press away. Keep elbows at about 45 degrees.',
    ],
    aliases: ['Incline Pushup', 'Elevated Push-Up', 'Bench Push-Up'],
    videoId: 'cfns5VDVVvk',
    videoTitle: 'How To Do An Incline Push Up',
    videoAuthor: 'Train With Adby - Personal Training Gym',
    videoSeconds: 133,
  ),
  ExerciseGuide(
    id: 'assisted-squat',
    name: 'Assisted Squat',
    primaryMuscles: ['Quads', 'Glutes'],
    secondaryMuscles: ['Hamstrings', 'Abs'],
    equipment: 'Door frame or support',
    cues: [
      'Hold a door frame or other support for balance.',
      'Sit your hips back and down, then push through the whole foot.',
    ],
    aliases: ['Supported Squat', 'Chair Squat'],
    videoId: 'R4q_G-qb6jM',
    videoTitle: 'Assisted Squats: WAY More Useful Than You Think!',
    videoAuthor: 'K boges',
    videoSeconds: 180,
  ),
  ExerciseGuide(
    id: 'bench-dip',
    name: 'Bench Dip',
    primaryMuscles: ['Triceps'],
    secondaryMuscles: ['Chest', 'Shoulders'],
    equipment: 'Bench',
    cues: [
      'Hands on the bench edge. Elbows point back.',
      'Lower until your elbows reach about 90 degrees, then press up without shrugging.',
    ],
    aliases: ['Triceps Bench Dip', 'Chair Dip'],
    videoId: 'c3ZGl4pAwZ4',
    videoTitle: 'How To: Bench Dip',
    videoAuthor: 'ScottHermanFitness',
    videoSeconds: 97,
  ),
  ExerciseGuide(
    id: 'dead-bug',
    name: 'Dead Bug',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors', 'Lower back'],
    equipment: 'Floor mat',
    cues: [
      'Lie on your back with arms up and knees over hips.',
      'Lower opposite arm and leg slowly. Keep your lower back pressed down.',
    ],
    aliases: ['Deadbug'],
    videoId: '4XLEnwUr1d8',
    videoTitle: 'Dead Bug - Abdominal / Core Exercise Guide',
    videoAuthor: 'Bodybuilding.com',
    videoSeconds: 72,
  ),
  ExerciseGuide(
    id: 'plank',
    name: 'Plank',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Shoulders', 'Glutes'],
    equipment: 'Floor mat',
    cues: [
      'Elbows under shoulders. Body in one straight line.',
      'Squeeze your glutes and brace your abs. Do not let your hips drop.',
    ],
    aliases: ['Forearm Plank', 'Front Plank'],
    videoId: 'pSHjTRCQxIw',
    videoTitle: 'How To: Plank',
    videoAuthor: 'ScottHermanFitness',
    videoSeconds: 77,
  ),
  ExerciseGuide(
    id: 'side-plank-hip-dip',
    name: 'Side Plank Hip Dip',
    primaryMuscles: ['Obliques'],
    secondaryMuscles: ['Abs', 'Shoulders', 'Glutes'],
    equipment: 'Floor mat',
    cues: [
      'Stack shoulders, hips and feet on one straight line.',
      'Lower your hip toward the floor, then lift back up.',
    ],
    aliases: ['Side Plank Hip Lift', 'Plank Hip Dip'],
    videoId: 'em4gADvYvMA',
    videoTitle: 'How to Do Plank Hip Dips',
    videoAuthor: 'Health',
    videoSeconds: 55,
  ),
  ExerciseGuide(
    id: 'superman-hold',
    name: 'Superman Hold',
    primaryMuscles: ['Lower back'],
    secondaryMuscles: ['Glutes', 'Hamstrings', 'Shoulders'],
    equipment: 'Floor mat',
    cues: [
      'Lie face down with arms and legs long.',
      'Lift chest and legs away from the floor. Reach long and keep your neck relaxed.',
    ],
    aliases: ['Superman', 'Superman Exercise'],
    videoId: 'LZoWdePF1NQ',
    videoTitle:
        'How To Do A SUPERMAN HOLD - Exercise Demonstration Video and Guide',
    videoAuthor: 'Live Lean TV Daily Exercises',
    videoSeconds: 26,
  ),
  ExerciseGuide(
    id: 'glute-bridge',
    name: 'Glute Bridge',
    primaryMuscles: ['Glutes'],
    secondaryMuscles: ['Hamstrings', 'Abs'],
    equipment: 'Floor mat',
    cues: [
      'Feet flat, knees bent, heels close to your hips.',
      'Squeeze your glutes to lift your hips. Keep your ribs down.',
    ],
    aliases: ['Hip Bridge'],
    videoId: 'OUgsJ8-Vi0E',
    videoTitle: 'How to Perform the Perfect Glute Bridge',
    videoAuthor: 'Airrosti Rehab Centers',
    videoSeconds: 140,
  ),
  ExerciseGuide(
    id: 'lying-leg-raise',
    name: 'Lying Leg Raise',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors'],
    equipment: 'Floor mat',
    cues: [
      'Lie on your back with your legs long.',
      'Lift your legs with your abs. Lower only as far as you can keep your back down.',
    ],
    aliases: ['Floor Leg Raise', 'Leg Raise'],
    videoId: 'xqTh6NqbAtM',
    videoTitle: 'How To Lying Leg Raise | How To Lying Knee Raise | Best Exercise for Lower Abs',
    videoAuthor: 'HASfit',
    videoSeconds: 93,
  ),
  ExerciseGuide(
    id: 'hollow-hold',
    name: 'Hollow Hold',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors', 'Quads'],
    equipment: 'Floor mat',
    cues: [
      'Press your lower back into the floor.',
      'Lift your shoulders and legs into a banana shape. Lower your legs if your back lifts.',
    ],
    aliases: ['Hollow Body Hold', 'Hollow Body'],
    videoId: 'hf00_b2sRdc',
    videoTitle: "How to Perfect Your Hollow Hold | Form Check | Men's Health",
    videoAuthor: "Men's Health",
    videoSeconds: 190,
  ),
  ExerciseGuide(
    id: 'scapular-pull-up',
    name: 'Scapular Pull-Up',
    primaryMuscles: ['Lats', 'Upper back'],
    secondaryMuscles: ['Biceps', 'Shoulders'],
    equipment: 'Pull-up bar',
    cues: [
      'Start in a dead hang with your arms straight.',
      'Pull your shoulder blades down and back to lift your body a little. Then relax.',
    ],
    aliases: ['Scap Pull-Up', 'Scapular Pullup'],
    videoId: '-ZIpSoTRsuE',
    videoTitle: 'Scapular Pull Ups (Beginner to Advanced Progressions)',
    videoAuthor: 'Zack Henderson',
    videoSeconds: 255,
  ),
  ExerciseGuide(
    id: 'pull-up',
    name: 'Pull-Up',
    primaryMuscles: ['Lats'],
    secondaryMuscles: ['Biceps', 'Upper back', 'Abs'],
    equipment: 'Pull-up bar',
    cues: [
      'Grip the bar slightly wider than your shoulders.',
      'Drive your elbows down to your ribs. Chin over the bar, then lower to a full hang.',
    ],
    aliases: ['Pullup', 'Wide-Grip Pull-Up'],
    videoId: 'eGo4IYlbE5g',
    videoTitle: 'The Perfect Pull Up - Do it right!',
    videoAuthor: 'Calisthenicmovement',
    videoSeconds: 272,
  ),
  ExerciseGuide(
    id: 'pike-push-up',
    name: 'Pike Push-Up',
    primaryMuscles: ['Shoulders'],
    secondaryMuscles: ['Triceps', 'Chest', 'Upper back'],
    equipment: 'Floor',
    cues: [
      'Hands under shoulders, hips high in a pike.',
      'Lower the crown of your head toward the floor, then press back up.',
    ],
    aliases: ['Pike Pushup'],
    videoId: 'lIZ_C4VJnmc',
    videoTitle: 'How to Master the Pike Pushup (Tutorial + Progressions)',
    videoAuthor: 'Chris Calisthenics',
    videoSeconds: 272,
  ),
  ExerciseGuide(
    id: 'australian-row',
    name: 'Australian Row',
    primaryMuscles: ['Upper back', 'Lats'],
    secondaryMuscles: ['Biceps', 'Shoulders'],
    equipment: 'Low bar or table',
    cues: [
      'Hang under a low bar with your body straight.',
      'Pull your chest to the bar, squeeze for a second, then lower slowly.',
    ],
    aliases: [
      'Inverted Row',
      'Aussie Pull-Up',
      'Australian Pull-Up',
      'Bodyweight Row',
    ],
    videoId: '5W8F6MzZ8Rk',
    videoTitle: 'Inverted Row Tutorial | With Progressions',
    videoAuthor: 'Andrew Alinda',
    videoSeconds: 287,
  ),
  ExerciseGuide(
    id: 'hanging-knee-raise',
    name: 'Hanging Knee Raise',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors', 'Obliques', 'Lats'],
    equipment: 'Pull-up bar',
    cues: [
      'Hang with your shoulders active and legs together.',
      'Curl your knees up toward your ribs without swinging. Lower slowly.',
    ],
    aliases: ['Knee Raise'],
    videoId: 'p9hhX_Sx5v0',
    videoTitle: 'The Hanging Knee Raise | A Tutorial',
    videoAuthor: 'Signum Fitness & Nutrition',
    videoSeconds: 45,
  ),
  ExerciseGuide(
    id: 'chin-up',
    name: 'Chin-Up',
    primaryMuscles: ['Lats', 'Biceps'],
    secondaryMuscles: ['Upper back', 'Abs'],
    equipment: 'Pull-up bar',
    cues: [
      'Use an underhand grip about shoulder width.',
      'Pull your elbows down to your sides. Lower under control to a full hang.',
    ],
    aliases: ['Chinup', 'Underhand Pull-Up'],
    videoId: 'e1YSApl-QcM',
    videoTitle: "PERFECT CHIN-UPS | The Only Chin-up Tutorial You'll Ever Need (Full Guide)",
    videoAuthor: 'Simonster Strength',
    videoSeconds: 250,
  ),
  ExerciseGuide(
    id: 'push-up',
    name: 'Push-Up',
    primaryMuscles: ['Chest'],
    secondaryMuscles: ['Triceps', 'Shoulders', 'Abs'],
    equipment: 'Floor',
    cues: [
      'Hands under shoulders. Body in one straight line.',
      'Lower your chest close to the floor with elbows at about 45 degrees. Press away.',
    ],
    aliases: ['Pushup', 'Press-Up'],
    videoId: 'IODxDxX7oi4',
    videoTitle: 'The Perfect Push Up | Do it right!',
    videoAuthor: 'Calisthenicmovement',
    videoSeconds: 217,
  ),
  ExerciseGuide(
    id: 'bulgarian-split-squat',
    name: 'Bulgarian Split Squat',
    primaryMuscles: ['Quads', 'Glutes'],
    secondaryMuscles: ['Hamstrings', 'Calves'],
    equipment: 'Bench or chair',
    cues: [
      'Rest the top of your back foot on a bench.',
      'Drop your back knee straight down. Drive through the front foot to stand.',
    ],
    aliases: ['Bulgarian Squat', 'Rear Foot Elevated Split Squat'],
    videoId: 'SkNsa3eBwLA',
    videoTitle: 'How to do the BULGARIAN SPLIT SQUAT! | 2 Minute Tutorial',
    videoAuthor: 'Max Euceda',
    videoSeconds: 119,
  ),
  ExerciseGuide(
    id: 'mountain-climbers',
    name: 'Mountain Climbers',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors', 'Shoulders', 'Quads'],
    equipment: 'Floor',
    cues: [
      'Start in a high plank with hands under your shoulders.',
      'Drive one knee toward your chest, then switch. Keep your hips low and steady.',
    ],
    aliases: ['Mountain Climber'],
    videoId: 'cnyTQDSE884',
    videoTitle: 'How to Do Mountain Climbers | The Right Way | Well+Good',
    videoAuthor: 'Well+Good',
    videoSeconds: 77,
  ),
  ExerciseGuide(
    id: 'side-plank',
    name: 'Side Plank',
    primaryMuscles: ['Obliques'],
    secondaryMuscles: ['Abs', 'Shoulders', 'Glutes'],
    equipment: 'Floor mat',
    cues: [
      'Elbow under shoulder, hips lifted high.',
      'Stack your shoulders, hips and feet. Hold a straight line and breathe.',
    ],
    aliases: ['Forearm Side Plank'],
    videoId: 'N_s9em1xTqU',
    videoTitle: 'Core Exercise: Side Plank',
    videoAuthor: "Children's Hospital Colorado",
    videoSeconds: 70,
  ),
  ExerciseGuide(
    id: 'chest-dip',
    name: 'Chest Dip',
    primaryMuscles: ['Chest'],
    secondaryMuscles: ['Triceps', 'Shoulders'],
    equipment: 'Dip bars',
    cues: [
      'Lean your chest slightly forward on the bars.',
      'Lower until your shoulders are just below your elbows. Press tall without shrugging.',
    ],
    aliases: ['Parallel Bar Dip', 'Dip'],
    videoId: '2z8JmcrW-As',
    videoTitle: 'The Perfect Dip | Do it right',
    videoAuthor: 'Calisthenicmovement',
    videoSeconds: 278,
  ),
  ExerciseGuide(
    id: 'archer-pull-up',
    name: 'Archer Pull-Up',
    primaryMuscles: ['Lats'],
    secondaryMuscles: ['Biceps', 'Upper back', 'Shoulders'],
    equipment: 'Pull-up bar',
    cues: [
      'Take a wide grip and pull toward one hand.',
      'Keep the other arm almost straight. Lower with control, then switch sides.',
    ],
    aliases: ['Archer Pullup'],
    videoId: '_LGLKUiQH5k',
    videoTitle: 'How-To: Archer Pull-Up [5 Progressions Tutorial]',
    videoAuthor: 'Pullup & Dip',
    videoSeconds: 77,
  ),
  ExerciseGuide(
    id: 'tuck-front-lever',
    name: 'Tuck Front Lever',
    primaryMuscles: ['Lats', 'Abs'],
    secondaryMuscles: ['Upper back', 'Biceps', 'Glutes'],
    equipment: 'Pull-up bar',
    cues: [
      'Hang from the bar and tuck your knees to your chest.',
      'Pull the bar toward your hips and keep your back flat like a table.',
    ],
    aliases: ['Tuck Lever', 'Front Lever Tuck'],
    videoId: 'lkGhntOoLNk',
    videoTitle: 'How To Tuck Front Lever | Tutorial & Progressions',
    videoAuthor: 'Andrew Alinda',
    videoSeconds: 277,
  ),
  ExerciseGuide(
    id: 'l-sit',
    name: 'L-Sit',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors', 'Triceps', 'Quads'],
    equipment: 'Parallel bars or floor',
    cues: [
      'Press your hands down and lock your elbows.',
      'Lift your hips and straighten your legs into an L shape. Keep your shoulders down.',
    ],
    aliases: ['L Sit', 'LSit', 'L-Sit Hold'],
    videoId: 'eywCpp0p7lg',
    videoTitle: 'The Perfect L-Sit Tutorial - Beginner Friendly',
    videoAuthor: 'STRIQfit',
    videoSeconds: 104,
  ),
  ExerciseGuide(
    id: 'nordic-curl',
    name: 'Nordic Curl Negative',
    primaryMuscles: ['Hamstrings'],
    secondaryMuscles: ['Glutes', 'Calves', 'Abs'],
    equipment: 'Anchor for ankles',
    cues: [
      'Kneel with your ankles anchored and torso tall.',
      'Lower your torso forward as slowly as you can. Push off the floor to return.',
    ],
    aliases: ['Nordic Hamstring Curl', 'Nordic Curl', 'Nordic Curl Negative'],
    videoId: 'dJ8LBl3U85g',
    videoTitle: 'THE BEST NORDIC CURL TUTORIAL | Master the Nordic Curl',
    videoAuthor: 'Simonster Strength',
    videoSeconds: 431,
  ),
  ExerciseGuide(
    id: 'jump-squat',
    name: 'Jump Squat',
    primaryMuscles: ['Quads', 'Glutes'],
    secondaryMuscles: ['Hamstrings', 'Calves'],
    equipment: 'Floor',
    cues: [
      'Squat down and swing your arms back.',
      'Jump as high as you can. Land soft with your knees over your toes.',
    ],
    aliases: ['Squat Jump'],
    videoId: 'BRfxI2Es2lE',
    videoTitle: 'How To Jump Squat',
    videoAuthor: 'PureGym',
    videoSeconds: 14,
  ),
  ExerciseGuide(
    id: 'explosive-push-up',
    name: 'Explosive Push-Up',
    primaryMuscles: ['Chest'],
    secondaryMuscles: ['Triceps', 'Shoulders', 'Abs'],
    equipment: 'Floor',
    cues: [
      'Lower into a push-up under control.',
      'Push the floor away hard so your hands leave the ground. Land soft.',
    ],
    aliases: ['Plyometric Push-Up', 'Power Push-Up', 'Clap Push-Up'],
    videoId: 'GR0ZL7f7u18',
    videoTitle: 'Plyometric Push Up Tutorial | WATCH THIS! | Explosive Strength Training',
    videoAuthor: 'Mike Dewar | J2FIT Strength & Conditioning',
    videoSeconds: 46,
  ),
  ExerciseGuide(
    id: 'high-pull-up',
    name: 'High Pull-Up',
    primaryMuscles: ['Lats'],
    secondaryMuscles: ['Biceps', 'Upper back', 'Abs'],
    equipment: 'Pull-up bar',
    cues: [
      'Pull as fast as you can and drive your elbows down.',
      'Aim your chest toward the bar. Lower under control.',
    ],
    aliases: ['High Pullup', 'Explosive Pull-Up'],
    videoId: 'SOdjZ_Ng6Vo',
    videoTitle: 'FASTEST Way to Learn HIGH PULL UPS',
    videoAuthor: 'Sam Nijland',
    videoSeconds: 265,
  ),
  ExerciseGuide(
    id: 'hanging-leg-raise',
    name: 'Hanging Leg Raise',
    primaryMuscles: ['Abs'],
    secondaryMuscles: ['Hip flexors', 'Obliques', 'Lats'],
    equipment: 'Pull-up bar',
    cues: [
      'Hang tall with legs straight and shoulders active.',
      'Lift your legs until your toes reach the bar. Lower slowly without swinging.',
    ],
    aliases: ['Toes to Bar', 'Hanging Straight Leg Raise'],
    videoId: 'S2QVHl6DoNo',
    videoTitle: 'Hanging Leg Raise (Toes to Bar) Tutorial | Beginner Calisthenics Tutorials',
    videoAuthor: 'Simonster Strength',
    videoSeconds: 230,
  ),
  ExerciseGuide(
    id: 'burpee',
    name: 'Burpee',
    primaryMuscles: ['Full body'],
    secondaryMuscles: [
      'Chest',
      'Quads',
      'Glutes',
      'Shoulders',
      'Triceps',
      'Abs',
    ],
    equipment: 'Floor',
    cues: [
      'Squat down, place hands on the floor and jump your feet back.',
      'Do a push-up, jump your feet in, then stand and jump. Find a steady pace.',
    ],
    aliases: ['Burpees'],
    videoId: 'G2hv_NYhM-A',
    videoTitle: 'How To Do Burpees With Proper Form',
    videoAuthor: 'BuiltLean',
    videoSeconds: 69,
  ),
  ExerciseGuide(
    id: 'bodyweight-squat',
    name: 'Bodyweight Squat',
    primaryMuscles: ['Quads', 'Glutes'],
    secondaryMuscles: ['Hamstrings', 'Calves', 'Abs'],
    equipment: 'Floor',
    cues: [
      'Feet about shoulder width, toes slightly out.',
      'Sit your hips back and down with your chest up. Drive through your whole foot.',
    ],
    aliases: ['Air Squat', 'Squat'],
    videoId: 'P-yaD24bUE8',
    videoTitle: 'Bodyweight Squat Tutorial - Proper Form and Technique',
    videoAuthor: 'Runna',
    videoSeconds: 47,
  ),
  ExerciseGuide(
    id: 'reverse-lunge',
    name: 'Reverse Lunge',
    primaryMuscles: ['Quads', 'Glutes'],
    secondaryMuscles: ['Hamstrings', 'Abs'],
    equipment: 'Floor',
    cues: [
      'Step one foot back and lower your back knee toward the floor.',
      'Keep your torso tall. Push through the front foot to return.',
    ],
    aliases: ['Backward Lunge'],
    videoId: 'M-w-SjY6Di0',
    videoTitle: 'Bodyweight Lunge Tutorial - Proper Form and Technique',
    videoAuthor: 'Runna',
    videoSeconds: 34,
  ),
  ExerciseGuide(
    id: 'wall-sit',
    name: 'Wall Sit',
    primaryMuscles: ['Quads'],
    secondaryMuscles: ['Glutes', 'Hamstrings'],
    equipment: 'Wall',
    cues: [
      'Back flat on the wall, thighs near parallel to the floor.',
      'Knees above ankles. Push through your heels and hold.',
    ],
    aliases: ['Wall Squat'],
    videoId: 'JaZNYM3zAP0',
    videoTitle: 'How To Do a Wall Sit | The Right Way | Well+Good',
    videoAuthor: 'Well+Good',
    videoSeconds: 100,
  ),
  ExerciseGuide(
    id: 'diamond-push-up',
    name: 'Diamond Push-Up',
    primaryMuscles: ['Triceps'],
    secondaryMuscles: ['Chest', 'Shoulders', 'Abs'],
    equipment: 'Floor',
    cues: [
      'Make a diamond with your thumbs and index fingers.',
      'Place hands under your chest. Lower with elbows close to your sides, then press up.',
    ],
    aliases: ['Triangle Push-Up', 'Close-Grip Push-Up'],
    videoId: 'J0DnG1_S92I',
    videoTitle: 'How To: Diamond Push-Up',
    videoAuthor: 'ScottHermanFitness',
    videoSeconds: 110,
  ),
  ExerciseGuide(
    id: 'decline-push-up',
    name: 'Decline Push-Up',
    primaryMuscles: ['Chest'],
    secondaryMuscles: ['Shoulders', 'Triceps', 'Abs'],
    equipment: 'Bench or step',
    cues: [
      'Place your feet on a bench and hands on the floor.',
      'Keep your body straight. Lower your chest toward the floor, then press up.',
    ],
    videoId: 'SKPab2YC8BE',
    videoTitle: 'How To: Decline Push-Up',
    videoAuthor: 'ScottHermanFitness',
    videoSeconds: 89,
  ),
  ExerciseGuide(
    id: 'negative-pull-up',
    name: 'Negative Pull-Up',
    primaryMuscles: ['Lats'],
    secondaryMuscles: ['Biceps', 'Upper back', 'Abs'],
    equipment: 'Pull-up bar',
    cues: [
      'Start with your chin over the bar, or jump up.',
      'Lower yourself as slowly as you can until your arms are straight. Repeat.',
    ],
    aliases: ['Eccentric Pull-Up'],
    videoId: 'gbPURTSxQLY',
    videoTitle: 'How To Do a Negative Pull-Up | Exercise Guide',
    videoAuthor: 'Bodybuilding.com',
    videoSeconds: 62,
  ),
  ExerciseGuide(
    id: 'russian-twist',
    name: 'Russian Twist',
    primaryMuscles: ['Obliques'],
    secondaryMuscles: ['Abs', 'Hip flexors'],
    equipment: 'Floor mat',
    cues: [
      'Sit with knees bent and lean back slightly.',
      'Rotate your ribs from side to side. Keep your chest tall and move with control.',
    ],
    aliases: ['Seated Twist'],
    videoId: '9V9csctSKj0',
    videoTitle: 'How To Do The Russian Twist Properly & The Best Progression For Beginners',
    videoAuthor: 'Fit Father Project - Fitness For Busy Fathers',
    videoSeconds: 266,
  ),
  ExerciseGuide(
    id: 'bicycle-crunch',
    name: 'Bicycle Crunch',
    primaryMuscles: ['Abs', 'Obliques'],
    secondaryMuscles: ['Hip flexors'],
    equipment: 'Floor mat',
    cues: [
      'Lie on your back with hands lightly behind your head.',
      'Bring one elbow toward the opposite knee while extending the other leg. Switch slowly.',
    ],
    aliases: ['Bicycle Crunches'],
    videoId: 'Iwyvozckjak',
    videoTitle: 'How to Do a Bicycle Crunch | Boot Camp Workout',
    videoAuthor: 'Howcast',
    videoSeconds: 116,
  ),
  ExerciseGuide(
    id: 'calf-raise',
    name: 'Calf Raise',
    primaryMuscles: ['Calves'],
    equipment: 'Floor or step',
    cues: [
      'Stand tall with feet hip width apart.',
      'Rise onto the balls of your feet as high as you can. Lower slowly.',
    ],
    aliases: ['Standing Calf Raise'],
    videoId: 'nnPGrBLNlaw',
    videoTitle: 'Calf Raises',
    videoAuthor: 'MGHOrthopaedics',
    videoSeconds: 27,
  ),
  ExerciseGuide(
    id: 'wall-handstand',
    name: 'Wall Handstand',
    primaryMuscles: ['Shoulders'],
    secondaryMuscles: ['Triceps', 'Abs', 'Upper back', 'Glutes'],
    equipment: 'Wall',
    cues: [
      'Kick up to the wall with hands under your shoulders.',
      'Push the floor away and squeeze your abs and glutes. Keep your body long.',
    ],
    aliases: ['Handstand', 'Handstand Hold', 'Wall Handstand Hold'],
    videoId: 'x5A0pLArpkI',
    videoTitle: 'KICKUP TO WALL HANDSTAND TECHNIQUE',
    videoAuthor: 'Robin Chee',
    videoSeconds: 59,
  ),
];
