# Balloon Pop Reflex

A tap-before-they-escape reaction game, built with Flutter. Balloons rise
from the bottom of the screen at an increasing rate; pop them before they
float off the top.

## Gameplay

- Tap a balloon to pop it and score.
- Watch for the black **bomb** balloons -- popping one costs a life instead
  of scoring. Letting a bomb escape off the top, on the other hand, is
  perfectly safe.
- Letting a real balloon escape costs a life. Losing all lives ends the run.
  Best score is saved locally.
- Spawn rate increases the longer you survive.

## Architecture

- `lib/game_logic.dart` — pure-Dart `BalloonPopGame` engine (spawn timing
  with a difficulty ramp, rise physics, tap-hit detection, escape/life
  handling). No Flutter imports, fully unit-testable.
- `lib/screens/game_screen.dart` — `Ticker`-driven UI, `CustomPaint`
  renderer, tap input.
- `lib/services/score_service.dart` — best-score persistence via
  `shared_preferences`.
- `lib/theme/app_theme.dart` — light Material 3 theme.

## Tests

`test/widget_test.dart` covers the engine in isolation: popping a balloon
in place and scoring, a miss doing nothing, popping a bomb costing a life
instead of scoring, a real balloon's escape costing a life while a bomb's
escape doesn't, game-over on the last life, and the spawn-interval
difficulty ramp shortening over time -- plus a widget test for the intro
overlay.

```
flutter test
```

## Run

```
flutter pub get
flutter run -d windows   # or any supported platform
```
