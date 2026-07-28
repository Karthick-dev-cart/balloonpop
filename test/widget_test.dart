import 'package:flutter_test/flutter_test.dart';

import 'package:balloonpop/game_logic.dart';
import 'package:balloonpop/main.dart';

void main() {
  test('popping a balloon at its exact position removes it and scores', () {
    final game = BalloonPopGame(width: 400, height: 600);
    game.balloons.add(Balloon(x: 100, y: 100, vy: 0, radius: 20, isBomb: false));
    final scoreBefore = game.score;

    final popped = game.popAt(100, 100);

    expect(popped, isTrue);
    expect(game.balloons, isEmpty);
    expect(game.score, equals(scoreBefore + 10));
  });

  test('tapping empty space does nothing', () {
    final game = BalloonPopGame(width: 400, height: 600);
    game.balloons.add(Balloon(x: 100, y: 100, vy: 0, radius: 20, isBomb: false));

    final popped = game.popAt(300, 300);

    expect(popped, isFalse);
    expect(game.balloons.length, equals(1));
    expect(game.score, equals(0));
  });

  test('popping a bomb costs a life instead of scoring', () {
    final game = BalloonPopGame(width: 400, height: 600);
    game.balloons.add(Balloon(x: 100, y: 100, vy: 0, radius: 20, isBomb: true));
    final livesBefore = game.lives;

    final popped = game.popAt(100, 100);

    expect(popped, isTrue);
    expect(game.lives, equals(livesBefore - 1));
    expect(game.score, equals(0));
  });

  test('a normal balloon that escapes off the top costs a life', () {
    final game = BalloonPopGame(width: 400, height: 600);
    game.balloons.add(Balloon(x: 100, y: -25, vy: 0, radius: 20, isBomb: false)); // already past the top edge
    final livesBefore = game.lives;

    game.update(0.0);

    expect(game.lives, equals(livesBefore - 1));
    expect(game.balloons, isEmpty);
  });

  test('a bomb balloon that escapes off the top does not cost a life', () {
    final game = BalloonPopGame(width: 400, height: 600);
    game.balloons.add(Balloon(x: 100, y: -25, vy: 0, radius: 20, isBomb: true));
    final livesBefore = game.lives;

    game.update(0.0);

    expect(game.lives, equals(livesBefore));
    expect(game.balloons, isEmpty);
  });

  test('losing all lives ends the game', () {
    final game = BalloonPopGame(width: 400, height: 600);
    game.lives = 1;
    game.balloons.add(Balloon(x: 100, y: -25, vy: 0, radius: 20, isBomb: false));

    game.update(0.0);

    expect(game.lives, equals(0));
    expect(game.gameOver, isTrue);
  });

  test('the spawn interval shortens as the game progresses (difficulty ramp)', () {
    final game = BalloonPopGame(width: 400, height: 600);
    final initialInterval = game.spawnInterval;

    game.update(30.0);

    expect(game.spawnInterval, lessThan(initialInterval));
  });

  testWidgets('Shows the intro overlay with a start button', (WidgetTester tester) async {
    await tester.pumpWidget(const BalloonPopApp());
    await tester.pump();

    expect(find.text('Balloon Pop'), findsWidgets);
    expect(find.text('Tap to start'), findsOneWidget);
  });
}
