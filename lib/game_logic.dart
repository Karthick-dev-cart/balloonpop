import 'dart:math';

class Balloon {
  Balloon({required this.x, required this.y, required this.vy, required this.radius, required this.isBomb});
  double x;
  double y;
  final double vy;
  final double radius;
  final bool isBomb;
}

/// A reflex/reaction game: balloons rise from the bottom of the screen at an
/// increasing rate; tap to pop them before they escape off the top. Popping
/// a bomb balloon costs a life instead of scoring -- but a bomb escaping
/// off the top is the *safe* outcome and costs nothing. No Flutter imports
/// -- fully unit-testable.
class BalloonPopGame {
  BalloonPopGame({required this.width, required this.height, Random? random}) : _random = random ?? Random() {
    reset();
  }

  final double width;
  final double height;
  final Random _random;

  static const double bombChance = 0.15;
  static const double balloonRadius = 20;

  late List<Balloon> balloons;
  late int score;
  late int lives;
  late bool gameOver;
  double _spawnTimer = 0;
  double _spawnInterval = 1.2;
  double _elapsed = 0;

  double get spawnInterval => _spawnInterval;

  void reset() {
    balloons = [];
    score = 0;
    lives = 3;
    gameOver = false;
    _spawnTimer = 0;
    _spawnInterval = 1.2;
    _elapsed = 0;
  }

  void _spawnBalloon() {
    final isBomb = _random.nextDouble() < bombChance;
    final x = _random.nextDouble() * width;
    final vy = 40 + _random.nextDouble() * 40;
    balloons.add(Balloon(x: x, y: height + balloonRadius, vy: vy, radius: balloonRadius, isBomb: isBomb));
  }

  void update(double dt) {
    if (gameOver) return;

    _elapsed += dt;
    _spawnInterval = max(0.4, 1.2 - _elapsed * 0.01);
    _spawnTimer += dt;
    while (_spawnTimer >= _spawnInterval) {
      _spawnTimer -= _spawnInterval;
      _spawnBalloon();
    }

    for (final b in balloons) {
      b.y -= b.vy * dt;
    }

    final escaped = balloons.where((b) => b.y + b.radius < 0).toList();
    for (final b in escaped) {
      if (!b.isBomb) lives--;
    }
    balloons.removeWhere((b) => b.y + b.radius < 0);

    if (lives <= 0) gameOver = true;
  }

  /// Returns true if a balloon was hit at ([tapX], [tapY]).
  bool popAt(double tapX, double tapY) {
    if (gameOver) return false;
    for (final b in balloons) {
      final dx = b.x - tapX, dy = b.y - tapY;
      if (dx * dx + dy * dy <= b.radius * b.radius) {
        balloons.remove(b);
        if (b.isBomb) {
          lives--;
          if (lives <= 0) gameOver = true;
        } else {
          score += 10;
        }
        return true;
      }
    }
    return false;
  }
}
