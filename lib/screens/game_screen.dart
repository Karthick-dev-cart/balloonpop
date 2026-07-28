import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../game_logic.dart';
import '../services/score_service.dart';

const _balloonColors = [
  Colors.redAccent,
  Colors.blueAccent,
  Colors.greenAccent,
  Colors.purpleAccent,
  Colors.orangeAccent,
];

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  BalloonPopGame? _game;
  late final Ticker _ticker;
  Duration? _lastElapsed;
  bool _started = false;
  int? _best;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    ScoreService.instance.getBest().then((value) {
      if (mounted) setState(() => _best = value);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _ensureGame(double width, double height) {
    if (_game != null || width <= 0 || height <= 0) return;
    _game = BalloonPopGame(width: width, height: height);
  }

  void _startGame() {
    _game?.reset();
    _lastElapsed = null;
    setState(() => _started = true);
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == null) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = ((elapsed - _lastElapsed!).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastElapsed = elapsed;

    _game!.update(dt);
    if (_game!.gameOver) {
      _ticker.stop();
      _onGameOver();
    }
    if (mounted) setState(() {});
  }

  Future<void> _onGameOver() async {
    final isBest = await ScoreService.instance.saveIfHigher(_game!.score);
    if (!mounted || !isBest) return;
    setState(() => _best = _game!.score);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Balloon Pop'),
        actions: [
          if (_started) IconButton(icon: const Icon(Icons.refresh), onPressed: _startGame),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _ensureGame(constraints.maxWidth, constraints.maxHeight);
            final game = _game;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                if (!_started || (game?.gameOver ?? false)) {
                  _startGame();
                } else {
                  game?.popAt(details.localPosition.dx, details.localPosition.dy);
                  setState(() {});
                }
              },
              child: Stack(
                children: [
                  if (game != null)
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _GamePainter(game: game),
                    ),
                  if (_started && game != null)
                    Positioned(
                      top: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Text(
                          'Score: ${game.score}   Lives: ${game.lives}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  if (!_started) _buildIntroOverlay(),
                  if (_started && (game?.gameOver ?? false)) _buildGameOverOverlay(game!),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIntroOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.4),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Balloon Pop', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            const Text('Tap balloons before they float off the top. Avoid the black bombs -- popping one costs a life.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
            const SizedBox(height: 12),
            if (_best != null) Text('Best: $_best', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _startGame, child: const Text('Tap to start')),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(BalloonPopGame game) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Game over', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text('Score: ${game.score}', style: const TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _startGame, child: const Text('Play again')),
          ],
        ),
      ),
    );
  }
}

class _GamePainter extends CustomPainter {
  _GamePainter({required this.game});
  final BalloonPopGame game;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE1F5FE));

    for (var i = 0; i < game.balloons.length; i++) {
      final b = game.balloons[i];
      final color = b.isBomb ? Colors.black87 : _balloonColors[i % _balloonColors.length];
      canvas.drawCircle(Offset(b.x, b.y), b.radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;
}
