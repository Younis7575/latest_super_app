import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/hub/catalog.dart';
import 'package:fuodz/hub/games.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

// ---- games ----

class GamePage extends StatefulWidget {
  const GamePage(this.h, this.i, {super.key});
  final Hub h;
  final Json i;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final board = GlobalKey<LoaderState<List<Json>>>();
  int round = 0;
  int? score;

  Hub get h => widget.h;

  Future<void> over(int s) async {
    if (!mounted) return;
    setState(() => score = s);
    // Playing needs no account; only the list of scores does.
    if (h.member == null || s <= 0) return;
    await Hub.attempt(context, () => h.post('kept', {'title': widget.i['title'], 'item_id': widget.i['id'], 'score': s}));
    board.currentState?.again();
  }

  @override
  Widget build(BuildContext context) {
    final key = ValueKey(round);
    final game = switch ('${widget.i['meta']['engine']}') {
      '2048' => Game2048(h, over, key: key),
      'memory' => MemoryGame(h, over, key: key),
      'snake' => SnakeGame(h, over, key: key),
      'tictactoe' => TicTacToe(h, over, key: key),
      _ => TapGame(h, over, key: key),
    };
    return Scaffold(
      appBar: AppBar(title: Text('${widget.i['title']}'), actions: [
        IconButton(
            tooltip: 'New game',
            onPressed: () => setState(() {
                  round++;
                  score = null;
                }),
            icon: const Icon(Icons.refresh)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (score != null)
          Box(h,
              color: h.accent,
              child: Column(children: [
                Text('Your score: $score', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Hub.on(h.accent))),
                if (h.member == null)
                  TextButton(
                      onPressed: () async {
                        if (await h.ready(context)) over(score!);
                      },
                      child: Text('Register to put it on the list', style: TextStyle(color: Hub.on(h.accent)))),
              ])),
        Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: game)),
        const Heading('Best scores'),
        SizedBox(
          height: 260,
          child: Loader<List<Json>>(h,
              key: board,
              load: () => loadList(h, 'items/${widget.i['id']}/scores'),
              builder: (context, rows, _) => ListView(children: [
                    if (rows.isEmpty) Text('Nobody has played yet.', style: TextStyle(color: h.faint)),
                    for (final (n, r) in rows.indexed) Line(h, '${n + 1}.  ${r['name']}', '${r['score']}'),
                  ])),
        ),
      ]),
    );
  }
}

// ---- radio ----

class RadioTab extends StatefulWidget {
  const RadioTab(this.h, {super.key});
  final Hub h;

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  final player = AudioPlayer();
  int? on;
  bool busy = false;

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> play(Json i) async {
    if (on == i['id']) {
      setState(() => on = null);
      await player.stop();
      return;
    }
    setState(() {
      on = i['id'];
      busy = true;
    });
    final s = '${i['meta']['stream'] ?? ''}';
    try {
      await player.setUrl(s.startsWith('http') ? s : '${Api.host}/storage/$s');
      // A short demo tune goes on for ever, like a station.
      await player.setLoopMode(LoopMode.one);
      if (on == i['id']) player.play();
    } catch (_) {
      if (mounted && on == i['id']) {
        setState(() => on = null);
        Hub.say(context, 'This station cannot be reached');
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    return Loader<List<Json>>(h,
        load: () => loadList(h, 'items'),
        builder: (context, rows, _) {
          final now = rows.where((r) => r['id'] == on).firstOrNull;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Center(
              child: Container(
                width: 230,
                height: 230,
                margin: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: h.accent, width: 3), gradient: RadialGradient(colors: [h.color, h.page])),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(now == null ? Icons.radio : Icons.graphic_eq, size: 72, color: h.accent),
                  const SizedBox(height: 8),
                  Text(now == null ? '${h.info['tagline']}' : '${now['title']}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                  if (now != null) Text(busy ? 'Connecting...' : 'On air', style: TextStyle(color: h.faint)),
                ]),
              ),
            ),
            for (final i in rows)
              Box(h,
                  onTap: () => play(i),
                  color: i['id'] == on ? h.strong.withOpacity(.22) : null,
                  child: Row(children: [
                    Pic(h, i['photo'], w: 56, height: 56, radius: 28),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${i['title']}', style: const TextStyle(fontWeight: FontWeight.w700)), Text('${i['subtitle']}  ${i['meta']['genre'] ?? ''}', style: TextStyle(color: h.faint))])),
                    Icon(i['id'] == on ? Icons.stop_circle : Icons.play_circle, size: 40, color: h.accent),
                  ])),
          ]);
        });
  }
}

// ---- language lessons ----

class LingoPage extends StatefulWidget {
  const LingoPage(this.h, this.i, {super.key});
  final Hub h;
  final Json i;

  @override
  State<LingoPage> createState() => _LingoPageState();
}

class _LingoPageState extends State<LingoPage> {
  final tts = FlutterTts();
  late final List<(String, String)> cards = [
    for (final l in lines(widget.i['meta']['cards']))
      if (l.contains('|')) (l.split('|')[0].trim(), l.split('|')[1].trim())
  ];
  // First look and listen, then the questions.
  int learn = 0, n = 0, right = 0;
  late final order = List.generate(cards.length, (i) => i)..shuffle();
  List<String> options = [];
  String? chosen;

  Hub get h => widget.h;
  bool get learning => learn < cards.length;

  @override
  void initState() {
    super.initState();
    tts.setLanguage('${widget.i['meta']['locale'] ?? 'en-US'}');
    tts.setSpeechRate(.42);
    if (cards.isNotEmpty) speak(cards.first.$1);
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  void speak(String s) => tts.speak(s);

  void question() {
    chosen = null;
    if (n >= cards.length) return;
    final answer = cards[order[n]].$2;
    final others = {for (final c in cards) c.$2}..remove(answer);
    options = [answer, ...(others.toList()..shuffle()).take(3)]..shuffle();
    speak(cards[order[n]].$1);
  }

  void next() => setState(() {
        if (learning) {
          learn++;
          learning ? speak(cards[learn].$1) : question();
        } else {
          n++;
          n < cards.length ? question() : finish();
        }
      });

  Future<void> finish() async {
    if (h.member == null) return;
    await Hub.attempt(context, () => h.post('kept', {'title': widget.i['title'], 'item_id': widget.i['id'], 'score': (right / cards.length * 100).round()}));
  }

  @override
  Widget build(BuildContext context) {
    final done = !learning && n >= cards.length;
    final step = learning ? learn : cards.length + n;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.i['title']}')),
      body: cards.isEmpty
          ? Empty(h, 'This lesson has no words yet')
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                LinearProgressIndicator(value: step / (cards.length * 2), minHeight: 10, borderRadius: BorderRadius.circular(8)),
                Expanded(
                  child: Center(
                    child: done
                        ? Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(right == cards.length ? Icons.emoji_events : Icons.check_circle, size: 90, color: h.accent),
                            const SizedBox(height: 12),
                            Text('$right of ${cards.length} right', style: Theme.of(context).textTheme.headlineSmall),
                          ])
                        : SingleChildScrollView(
                            child: Column(children: [
                              Text(learning ? 'Listen and remember' : 'What does it mean?', style: TextStyle(color: h.faint)),
                              const SizedBox(height: 16),
                              Text(cards[learning ? learn : order[n]].$1, textAlign: TextAlign.center, style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: h.strong)),
                              if (learning) Padding(padding: const EdgeInsets.only(top: 8), child: Text(cards[learn].$2, style: const TextStyle(fontSize: 22))),
                              IconButton.filledTonal(tooltip: 'Listen', iconSize: 34, onPressed: () => speak(cards[learning ? learn : order[n]].$1), icon: const Icon(Icons.volume_up)),
                              const SizedBox(height: 16),
                              if (!learning)
                                for (final o in options)
                                  Box(h,
                                      color: chosen == null
                                          ? null
                                          : o == cards[order[n]].$2
                                              ? const Color(0xFFBFE8CB)
                                              : o == chosen
                                                  ? const Color(0xFFF6C6C6)
                                                  : null,
                                      onTap: chosen != null
                                          ? null
                                          : () => setState(() {
                                                chosen = o;
                                                if (o == cards[order[n]].$2) right++;
                                              }),
                                      child: Center(child: Text(o, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)))),
                            ]),
                          ),
                  ),
                ),
                FilledButton(onPressed: done ? () => Navigator.pop(context) : (learning || chosen != null ? next : null), child: Text(done ? 'Finish' : 'Next')),
              ]),
            ),
    );
  }
}

// ---- breathing and other exercises ----

class ExercisePage extends StatefulWidget {
  const ExercisePage(this.h, this.i, {super.key});
  final Hub h;
  final Json i;

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  late final steps = lines(widget.i['meta']['steps']);
  late final int total = (Hub.number(widget.i['meta']['minutes'] ?? 2) * 60).round();
  Timer? timer;
  int second = 0;

  /// "Breathe in for 4" lasts four seconds; other steps share the time.
  late final List<int> times = [
    for (final s in steps)
      int.tryParse(RegExp(r'for (\d+)').firstMatch(s)?.group(1) ?? '') ?? max(8, total ~/ max(1, steps.length))
  ];

  int get step {
    if (steps.isEmpty) return 0;
    var s = second % max(1, times.fold<int>(0, (a, b) => a + b));
    for (var i = 0; i < times.length; i++) {
      if (s < times[i]) return i;
      s -= times[i];
    }
    return 0;
  }

  void toggle() {
    if (timer != null) {
      timer!.cancel();
      setState(() => timer = null);
      return;
    }
    if (second >= total) second = 0;
    setState(() => timer = Timer.periodic(const Duration(seconds: 1), (t) {
          setState(() => second++);
          if (second >= total) {
            t.cancel();
            timer = null;
            HapticFeedback.mediumImpact();
          }
        }));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    final text = steps.isEmpty ? '' : steps[step];
    final running = timer != null;
    final big = running && (text.contains(' in ') || text.startsWith('Hold') && step == 1);
    final left = total - second;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.i['title']}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Expanded(
            child: Center(
              child: AnimatedContainer(
                duration: Duration(seconds: steps.isEmpty ? 1 : min(times[step], 6)),
                curve: Curves.easeInOut,
                width: big ? 290 : 190,
                height: big ? 290 : 190,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [h.color, h.accent])),
                child: Text(second >= total ? 'Well done' : running ? text : 'Ready?', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          Text('${left ~/ 60}:${'${left % 60}'.padLeft(2, '0')}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w300)),
          Text('${widget.i['description']}', textAlign: TextAlign.center, style: TextStyle(color: h.faint)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: toggle, child: Text(running ? 'Pause' : 'Start'))),
        ]),
      ),
    );
  }
}

// ---- courses ----

class CoursePage extends StatefulWidget {
  const CoursePage(this.h, this.i, this.e, {super.key});
  final Hub h;
  final Json i, e;

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  late Json e = widget.e;
  late final all = lines(widget.i['meta']['lessons']);
  int? open;

  Hub get h => widget.h;
  List get done => e['data']['done'] as List? ?? [];

  Future<void> tick(int n) async {
    final r = await Hub.attempt(context, () => h.post('lessons/${e['id']}', {'lesson': n}));
    if (r != null && mounted) {
      setState(() {
        e = Json.from(r['data']);
        open = n + 1 < all.length ? n + 1 : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('${widget.i['title']}')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Box(h,
              color: h.strong,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e['status'] == 'done' ? 'Finished. Well done!' : '${done.length} of ${all.length} lessons', style: TextStyle(color: Hub.on(h.strong), fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: all.isEmpty ? 0 : done.length / all.length, minHeight: 8, color: h.accent, backgroundColor: Colors.white24, borderRadius: BorderRadius.circular(8)),
              ])),
          for (final (n, l) in all.indexed)
            Builder(builder: (_) {
              final p = l.split('|').map((x) => x.trim()).toList();
              return Box(h,
                  onTap: () => setState(() => open = open == n ? null : n),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(done.contains(n) ? Icons.check_circle : Icons.play_circle_outline, color: done.contains(n) ? const Color(0xFF2E9E5B) : h.strong),
                      const SizedBox(width: 12),
                      Expanded(child: Text(p[0], style: const TextStyle(fontWeight: FontWeight.w700))),
                      if (p.length > 1) Text('${p[1]} min', style: TextStyle(color: h.faint)),
                    ]),
                    if (open == n) ...[
                      const SizedBox(height: 12),
                      Text(p.length > 2 ? p.sublist(2).join('|') : 'No text yet.', style: const TextStyle(fontSize: 16, height: 1.55)),
                      const SizedBox(height: 12),
                      if (!done.contains(n)) FilledButton(onPressed: () => tick(n), child: const Text('I have done this lesson')),
                    ],
                  ]));
            }),
        ]),
      );
}

// ---- AI tools ----

class AiPage extends StatefulWidget {
  const AiPage(this.h, this.i, {super.key});
  final Hub h;
  final Json i;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final text = TextEditingController();
  String? answer;
  bool busy = false;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (text.text.trim().isEmpty) return;
    if (!await widget.h.ready(context) || !mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    final r = await Hub.attempt(context, () => widget.h.post('items/${widget.i['id']}/ask', {'text': text.text.trim()}));
    if (mounted) {
      setState(() {
        busy = false;
        if (r != null) answer = '${r['data']['data']['text']}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.h, m = widget.i['meta'];
    return Scaffold(
      appBar: AppBar(title: Text('${widget.i['title']}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Icon(iconOf(m['icon']), size: 60, color: h.accent),
        const SizedBox(height: 8),
        Text('${widget.i['subtitle']}', textAlign: TextAlign.center, style: TextStyle(color: h.faint)),
        const SizedBox(height: 16),
        TextField(controller: text, minLines: 4, maxLines: 10, decoration: InputDecoration(hintText: '${m['hint'] ?? 'Type here'}')),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: busy ? null : send, icon: const Icon(Icons.auto_awesome), label: Text(busy ? 'Thinking...' : 'Go')),
        const SizedBox(height: 8),
        Text('Your text is sent to Google\'s AI to get the answer. Answers can be wrong.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: h.faint)),
        if (busy) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
        if (answer != null) AnswerBox(h, answer!),
      ]),
    );
  }
}

class AnswerBox extends StatelessWidget {
  const AnswerBox(this.h, this.text, {super.key});
  final Hub h;
  final String text;

  @override
  Widget build(BuildContext context) => Box(h,
      margin: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SelectableText(text, style: const TextStyle(fontSize: 16, height: 1.5)),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          IconButton(
              tooltip: 'Copy',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: text));
                Hub.say(context, 'Copied');
              },
              icon: const Icon(Icons.copy)),
          IconButton(tooltip: 'Share', onPressed: () => Share.share(text), icon: const Icon(Icons.share_outlined)),
        ]),
      ]));
}
