# Calis

Calis is a personal calisthenics app for Android, built with Flutter. It holds
ready plans, custom plans, a 40-move exercise library with real pictures, muscle
targets and in-app tutorial videos, a workout player with rest timers, a
standalone interval timer, and a body tracker with a calendar and chart.

## What is inside

- **Today** – your next recommended plan, your three-stage path (Beginner →
  Intermediate → Advanced), a weekly strip, and quick access to plans.
- **Workouts** – six ready plans, two per level:
  - Beginner: First Steps, Core Foundations
  - Intermediate: Pull Power, Full Body Flow
  - Advanced: Bar Strength, Explosive Athlete

  Every ready plan has a bundled cover picture and its own short overview clip.
  Plans can be started, customized (this makes a personal copy), or edited.
- **Exercise library** – 40 calisthenics and bodyweight moves, including every
  move in the ready plans. Search by name or muscle. Filter by All, Chest, Back,
  Shoulders, Arms, Core, Glutes, Legs or Full body. Each move has:
  - a real picture taken from its tutorial video
  - main muscles and extra muscles worked
  - equipment and short form cues
  - a real YouTube tutorial video
- **Workout detail** – every exercise row shows its picture, main muscles,
  sets and reps or time, rest time and cue. Tap an exercise to open its guide:
  main and extra muscles, form cues, tutorial video and video credit. The
  overview clip appears only when the workout has one.
- **Workout player** – rep sets wait for "Set done"; timed sets count down by
  themselves. After each set, the rest timer starts automatically. You can
  pause/resume, add 15 seconds to rest, skip rest, finish a timed set early, or
  finish early and save a partial session. The "Form" button opens the current
  exercise guide with its tutorial video (during rest, it shows the next move).
  The session timer keeps running while the guide is open. The screen stays
  awake while a session is open, and a beep plus vibration marks set and rest
  changes.
- **Create workout** – choose a name, difficulty and description. Add moves
  from the exercise library. For each move, set sets, reps or seconds, rest time
  and an optional form cue. Reorder or remove exercises. A cover picture and
  overview clip are optional:
  - without your own cover, Calis uses the first exercise picture
  - without an overview clip, every exercise still has its own tutorial video
  - gallery pictures and clips you do pick are copied into the app's private
    storage, so they keep working if the gallery file is deleted
- **Video and pictures** –
  - Exercise tutorials are streamed from YouTube and play inside Calis through
    the official embedded YouTube player. The player starts only when you tap
    play. Use the player's fullscreen button to see it larger.
  - Exercise pictures are the YouTube thumbnails for those same tutorials, so
    the picture always matches the video. They load from the internet.
  - Ready-plan overview clips are bundled MP4 files and play offline with
    play/pause, a scrubber, elapsed time and loop. No external player is opened.
  - All tutorial sources are listed in `EXERCISE_CREDITS.md`.
- **Timer** – standalone interval timer with a 5-second get-ready count, work,
  rest and rounds. Includes Classic, Tabata, Power and Sprint presets. Settings
  are remembered. It keeps running while you switch tabs.
- **Progress → Training** – weekly goal, sessions, total time, streak, weekly
  day strip, and recent sessions (complete or partial).
- **Progress → Body** – weight (kg) and body fat (%) check-ins, one per calendar
  day. Includes:
  - latest values and change since the first log
  - a line chart with Weight / Body fat switch and 1M / 3M / 6M / All ranges
  - a monthly calendar with dots for days that have data
  - tap a day to view, add, edit or delete its check-in
  - a recent check-ins list
- **Hero animation** – the cover picture on a workout card flies into the
  workout detail page.

## Internet and offline use

Your plans, sessions, body check-ins and settings stay on the phone. No account
and no cloud sync are needed. Daily workout tools work without internet,
including the bundled ready-plan overview clips, timers, progress and body
tracker.

Exercise pictures and tutorial videos come from YouTube, so they need internet.
If you are offline or a video is removed by its owner, the move still shows its
muscle guide and form cues; a custom workout with no cover or overview clip
shows a plain fitness placeholder.

## Run it

```bash
flutter pub get
flutter run            # with an Android phone or emulator connected
```

Build a release APK for your phone:

```bash
flutter build apk --release
# calisthenics_app/build/app/outputs/flutter-apk/app-release.apk
```

The APK is signed with the local debug key, which is fine for personal
sideloading. Install it with
`adb install -r build/app/outputs/flutter-apk/app-release.apk` or copy it to the
phone and open it.

> The project was generated for Android and iOS. The release APK was built with
> Flutter 3.50.3. Checks were done with `flutter analyze`, unit and widget
> tests, and rendered phone-size screenshots of the new library and guide
> screens. The local Android emulator could not start because hardware
> acceleration is not installed on this machine, so real YouTube playback,
> thumbnail loading, gallery picking and wake lock were not run on a device
> here. Test those on your phone after installing the APK. Tutorial playback
> uses the phone's Android WebView and needs internet.

## Data and privacy

Personal data stays in the app's private documents folder:

- `calis_data.json` – custom plans, session history, body check-ins, settings
- `media/` – pictures and videos picked for custom plans

There is no account and no cloud sync. Clearing the app data or uninstalling
the app removes all personal plans and check-ins. Exercise tutorial videos are
not downloaded or stored by Calis; the embedded YouTube player streams them on
request.

## Project layout

```
lib/
  main.dart                 app entry, storage location, portrait lock
  app.dart                  MaterialApp and provider
  data/
    app_repository.dart     JSON repository and private media files
    ready_workouts.dart     six ready plans linked to library moves
    exercise_library.dart   40 moves: muscles, cues, YouTube IDs, credits
  models/                   workout, exercise, session, body metric, settings
  state/                    AppController (ChangeNotifier)
  screens/home/             Today tab
  screens/workouts/         library list, exercise picker, detail, guide sheet,
                            editor, active player
  screens/timer/            interval timer
  screens/progress/         training stats, body tracker, check-in sheet
  widgets/                  cards, cover, video player, tutorial player,
                            exercise thumbnail, muscle chips, chart, badges
  theme/                    colors, typography, level styles
  utils/                    formatting, progress rules, feedback
assets/
  videos/                   six CC0 overview clips + credits
  images/workouts/          six cover frames
  fonts/                    Barlow and Barlow Condensed (OFL)
  sounds/beep.wav
  icon/                     launcher icon source
test/                       28 unit and widget tests
tool/
  extract_covers.py         rebuild covers from the bundled videos
  make_assets.py            rebuild the beep and launcher icon
```

## Checks run

```bash
flutter analyze     # no issues
flutter test        # 28 tests pass
flutter build apk --release
```

See `EXERCISE_CREDITS.md` for the 40 exercise tutorial sources and
`assets/videos/CREDITS.md` for the bundled clip, cover and font credits.
