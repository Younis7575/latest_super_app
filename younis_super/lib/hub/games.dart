import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fuodz/hub/hub.dart';

typedef Over = void Function(int score);

/// Finger movements inside the board; the page behind it must not scroll.
class _Swipe extends StatelessWidget {
  const _Swipe({required this.onMove, required this.child});
  final void Function(int dx, int dy) onMove;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: (d) => onMove((d.primaryVelocity ?? 0) > 0 ? 1 : -1, 0),
        onVerticalDragEnd: (d) => onMove(0, (d.primaryVelocity ?? 0) > 0 ? 1 : -1),
        child: child,
      );
}

class Game2048 extends StatefulWidget {
  const Game2048(this.h, this.over, {super.key});
  final Hub h;
  final Over over;

  /// Moves one line to its start and joins equal neighbours once. Returns the line and the points.
  static (List<int>, int) slide(List<int> line) {
    final v = line.where((x) => x != 0).toList();
    final out = <int>[];
    var points = 0;
    for (var i = 0; i < v.length; i++) {
      if (i + 1 < v.length && v[i] == v[i + 1]) {
        out.add(v[i] * 2);
        points += v[i] * 2;
        i++;
      } else {
        out.add(v[i]);
      }
    }
    return ([...out, ...List.filled(line.length - out.length, 0)], points);
  }

  @override
  State<Game2048> createState() => _Game2048State();
}

class _Game2048State extends State<Game2048> {
  final r = Random();
  List<int> b = List.filled(16, 0);
  int score = 0;
  bool end = false;

  @override
  void initState() {
    super.initState();
    drop();
    drop();
  }

  void drop() {
    final free = [for (var i = 0; i < 16; i++) if (b[i] == 0) i];
    if (free.isNotEmpty) b[free[r.nextInt(free.length)]] = r.nextInt(10) == 0 ? 4 : 2;
  }

  List<int> _line(int n, int dx, int dy) => [
        for (var k = 0; k < 4; k++)
          dx != 0 ? n * 4 + (dx < 0 ? k : 3 - k) : (dy < 0 ? k : 3 - k) * 4 + n
      ];

  (List<int>, int) moved(int dx, int dy) {
    final next = [...b];
    var points = 0;
    for (var n = 0; n < 4; n++) {
      final at = _line(n, dx, dy);
      final (l, p) = Game2048.slide([for (final i in at) b[i]]);
      points += p;
      for (var k = 0; k < 4; k++) {
        next[at[k]] = l[k];
      }
    }
    return (next, points);
  }

  bool same(List<int> x) => [for (var i = 0; i < 16; i++) x[i] == b[i]].every((v) => v);

  void move(int dx, int dy) {
    if (end) return;
    final (next, p) = moved(dx, dy);
    if (same(next)) return;
    setState(() {
      b = next;
      score += p;
      drop();
      end = [(1, 0), (-1, 0), (0, 1), (0, -1)].every((d) => same(moved(d.$1, d.$2).$1));
    });
    if (end) widget.over(score);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text('$score', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _Swipe(
          onMove: move,
          child: AspectRatio(
            aspectRatio: 1,
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final v in b)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: v == 0 ? Colors.white10 : Color.lerp(widget.h.color, widget.h.accent, (log(v) / log(2048)).clamp(0, 1)),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(v == 0 ? '' : '$v', style: TextStyle(fontSize: v > 512 ? 22 : 28, fontWeight: FontWeight.w900, color: v >= 256 ? Colors.black : Colors.white)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('Swipe on the board', style: TextStyle(color: widget.h.faint)),
        // A finished board is worth something too.
        if (!end && score > 0) TextButton(onPressed: () { setState(() => end = true); widget.over(score); }, child: const Text('Stop here')),
      ]);
}

class MemoryGame extends StatefulWidget {
  const MemoryGame(this.h, this.over, {super.key});
  final Hub h;
  final Over over;

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  static const icons = [Icons.pets, Icons.star, Icons.favorite, Icons.anchor, Icons.cake, Icons.flight, Icons.sunny, Icons.key];
  late final cards = [...icons, ...icons]..shuffle();
  final Set<int> found = {};
  final List<int> up = [];
  int tries = 0;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void turn(int i) {
    if (up.length == 2 || up.contains(i) || found.contains(i)) return;
    setState(() => up.add(i));
    if (up.length < 2) return;
    tries++;
    if (cards[up[0]] == cards[up[1]]) {
      setState(() {
        found.addAll(up);
        up.clear();
      });
      if (found.length == cards.length) widget.over(max(10, 200 - (tries - 8) * 10));
    } else {
      timer = Timer(const Duration(milliseconds: 750), () => setState(up.clear));
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text('$tries tries', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < cards.length; i++)
                Semantics(
                  button: true,
                  label: 'Card ${i + 1}',
                  child: Material(
                    color: found.contains(i) ? widget.h.accent : up.contains(i) ? Colors.white : widget.h.color,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                        onTap: () => turn(i),
                        child: Icon(found.contains(i) || up.contains(i) ? cards[i] : Icons.question_mark, size: 34, color: found.contains(i) || up.contains(i) ? Colors.black87 : Colors.white38)),
                  ),
                ),
            ],
          ),
        ),
      ]);
}

class SnakeGame extends StatefulWidget {
  const SnakeGame(this.h, this.over, {super.key});
  final Hub h;
  final Over over;

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame> {
  static const n = 16;
  final r = Random();
  List<Point<int>> s = [const Point(4, 8), const Point(3, 8), const Point(2, 8)];
  Point<int> dir = const Point(1, 0), next = const Point(1, 0), food = const Point(11, 8);
  Timer? timer;
  bool end = false;

  int get score => (s.length - 3) * 10;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void go(int dx, int dy) {
    if (end) return;
    // Not straight back into itself.
    if (dx != -dir.x || dy != -dir.y) next = Point(dx, dy);
    timer ??= Timer.periodic(const Duration(milliseconds: 190), (_) => step());
    setState(() {});
  }

  void step() {
    dir = next;
    final head = s.first + dir;
    final eats = head == food;
    final body = eats ? s : s.sublist(0, s.length - 1);
    if (head.x < 0 || head.y < 0 || head.x >= n || head.y >= n || body.contains(head)) {
      timer?.cancel();
      setState(() => end = true);
      return widget.over(score);
    }
    setState(() {
      s = [head, ...body];
      if (eats) {
        do {
          food = Point(r.nextInt(n), r.nextInt(n));
        } while (s.contains(food));
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text('$score', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _Swipe(
          onMove: go,
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(size: Size.infinite, painter: _SnakePaint(List.of(s), food, widget.h)),
              if (timer == null) const Text('Press an arrow to start'),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        for (final row in [
          [(Icons.keyboard_arrow_up, 'Up', 0, -1)],
          [(Icons.keyboard_arrow_left, 'Left', -1, 0), (Icons.keyboard_arrow_down, 'Down', 0, 1), (Icons.keyboard_arrow_right, 'Right', 1, 0)]
        ])
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final (icon, name, dx, dy) in row)
              Padding(padding: const EdgeInsets.all(4), child: IconButton.filledTonal(tooltip: name, iconSize: 32, onPressed: () => go(dx, dy), icon: Icon(icon))),
          ]),
      ]);
}

class _SnakePaint extends CustomPainter {
  _SnakePaint(this.s, this.food, this.h);
  final List<Point<int>> s;
  final Point<int> food;
  final Hub h;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.width / _SnakeGameState.n;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)), Paint()..color = Colors.white10);
    canvas.drawCircle(Offset((food.x + .5) * c, (food.y + .5) * c), c * .42, Paint()..color = const Color(0xFFFF5252));
    for (final (i, p) in s.indexed) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(p.x * c + 1, p.y * c + 1, c - 2, c - 2), Radius.circular(c * .3)), Paint()..color = i == 0 ? h.accent : h.accent.withOpacity(.7));
    }
  }

  @override
  bool shouldRepaint(_SnakePaint old) => true;
}

class TicTacToe extends StatefulWidget {
  const TicTacToe(this.h, this.over, {super.key});
  final Hub h;
  final Over over;

  static const wins = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]];

  static String? winner(List<String> b) {
    for (final w in wins) {
      if (b[w[0]].isNotEmpty && b[w[0]] == b[w[1]] && b[w[0]] == b[w[2]]) return b[w[0]];
    }
    return null;
  }

  @override
  State<TicTacToe> createState() => _TicTacToeState();
}

class _TicTacToeState extends State<TicTacToe> {
  final r = Random();
  List<String> b = List.filled(9, '');
  int won = 0;
  String? message;

  /// Wins if it can, blocks most of the time, otherwise anything.
  int think() {
    final free = [for (var i = 0; i < 9; i++) if (b[i].isEmpty) i];
    for (final who in ['O', if (r.nextInt(4) > 0) 'X']) {
      for (final i in free) {
        if (TicTacToe.winner([...b]..[i] = who) == who) return i;
      }
    }
    return free.contains(4) && r.nextBool() ? 4 : free[r.nextInt(free.length)];
  }

  void put(int i) {
    if (b[i].isNotEmpty || message != null) return;
    setState(() {
      b[i] = 'X';
      if (TicTacToe.winner(b) == null && b.any((x) => x.isEmpty)) b[think()] = 'O';
      final w = TicTacToe.winner(b);
      if (w == 'X') {
        won++;
        message = 'You win!';
      } else if (w == 'O') {
        message = 'The phone wins';
      } else if (b.every((x) => x.isNotEmpty)) {
        message = 'Nobody wins';
      }
    });
    // A series ends with the first defeat; its score is the number of wins.
    if (message == 'The phone wins') widget.over(won);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(message ?? 'You are X', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        Text('Wins in a row: $won', style: TextStyle(color: widget.h.faint)),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < 9; i++)
                Semantics(
                  button: true,
                  label: 'Field ${i + 1} ${b[i]}',
                  child: Material(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(onTap: () => put(i), child: Center(child: Text(b[i], style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: b[i] == 'X' ? widget.h.accent : Colors.white)))),
                  ),
                ),
            ],
          ),
        ),
        if (message != null)
          TextButton(
              onPressed: () => setState(() {
                    if (message == 'The phone wins') won = 0;
                    b = List.filled(9, '');
                    message = null;
                  }),
              child: const Text('Next round')),
      ]);
}

class TapGame extends StatefulWidget {
  const TapGame(this.h, this.over, {super.key});
  final Hub h;
  final Over over;

  @override
  State<TapGame> createState() => _TapGameState();
}

class _TapGameState extends State<TapGame> {
  final r = Random();
  int score = 0, left = 20;
  double x = .5, y = .5;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void hit() {
    if (left == 0) return;
    timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => left--);
      if (left == 0) {
        t.cancel();
        widget.over(score);
      }
    });
    setState(() {
      score++;
      x = r.nextDouble();
      y = r.nextDouble();
    });
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text('$score   ${left}s', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
            child: Align(
              alignment: Alignment(x * 1.8 - .9, y * 1.8 - .9),
              child: Semantics(
                button: true,
                label: 'Target',
                child: GestureDetector(
                  onTapDown: (_) => hit(),
                  child: CircleAvatar(radius: 34, backgroundColor: left == 0 ? Colors.grey : widget.h.accent, child: Icon(Icons.touch_app, color: Hub.on(widget.h.accent))),
                ),
              ),
            ),
          ),
        ),
      ]);
}
