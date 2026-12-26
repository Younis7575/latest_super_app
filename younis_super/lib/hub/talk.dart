import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:permission_handler/permission_handler.dart';

Widget face(Hub h, Json p, {double r = 24}) => CircleAvatar(
    radius: r,
    backgroundColor: h.strong,
    child: Text('${p['name']}'.isEmpty ? '?' : '${p['name']}'.characters.first.toUpperCase(), style: TextStyle(color: Hub.on(h.strong), fontSize: r * .8, fontWeight: FontWeight.w700)));

/// People are found by their exact email, phone or code, so nobody can read the list of users.
Future<Json?> findPerson(BuildContext context, Hub h) async {
  if (!await h.ready(context) || !context.mounted) return null;
  final c = TextEditingController();
  return h.sheet<Json>(
      context,
      Builder(builder: (b) {
        Future<void> go() async {
          if (c.text.trim().isEmpty) return;
          final r = await Hub.attempt(b, () => h.get('find', {'key': c.text.trim()}));
          if (r != null && b.mounted) Navigator.pop(b, Json.from(r['data']));
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Who are you looking for?', style: Theme.of(b).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(controller: c, autofocus: true, onSubmitted: (_) => go(), decoration: const InputDecoration(labelText: 'Email, phone or code')),
          const SizedBox(height: 14),
          FilledButton(onPressed: go, child: const Text('Find')),
        ]);
      }));
}

/// Runs something again and again while the page is open.
mixin Every<T extends StatefulWidget> on State<T> {
  Timer? _timer;
  bool _busy = false;

  void every(Duration d, Future<void> Function() f) {
    Future<void> run() async {
      if (_busy || !mounted) return;
      _busy = true;
      try {
        await f();
      } on HubError catch (_) {
        // The next round tries again.
      } finally {
        _busy = false;
      }
    }

    run();
    _timer = Timer.periodic(d, (_) => run());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// ---- chat ----

class ChatsTab extends StatefulWidget {
  const ChatsTab(this.h, {super.key});
  final Hub h;

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> with Every {
  List<Json>? rows;
  Hub get h => widget.h;

  @override
  void initState() {
    super.initState();
    every(const Duration(seconds: 5), load);
    h.addListener(load);
  }

  @override
  void dispose() {
    h.removeListener(load);
    super.dispose();
  }

  Future<void> load() async {
    if (h.user == null) return;
    try {
      final r = await loadList(h, 'chats');
      if (mounted) setState(() => rows = r);
    } on HubError catch (_) {}
  }

  Future<void> open(Json p) async {
    if (!await h.ready(context) || !mounted) return;
    await h.open(context, ChatPage(h, p));
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
            heroTag: null,
            tooltip: 'New chat',
            onPressed: () async {
              final p = await findPerson(context, h);
              if (p != null) open(p);
            },
            child: const Icon(Icons.add_comment)),
        body: h.user == null
            ? Empty(h, 'Login to talk to other people', action: 'Login', onAction: () async {
                if (await h.ready(context)) load();
              })
            : rows == null
                ? const Center(child: CircularProgressIndicator())
                : rows!.isEmpty
                    ? Empty(h, 'No chats yet. Start one with the button below.', icon: Icons.forum_outlined)
                    : ListView(children: [
                        for (final c in rows!)
                          ListTile(
                              onTap: () => open(Json.from(c['user'])),
                              leading: face(h, Json.from(c['user'])),
                              title: Text('${c['user']['name']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text('${c['mine'] == true ? 'You: ' : ''}${c['text']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text(dayTime(at(c['at'])!), style: TextStyle(fontSize: 11, color: h.faint)),
                                if (c['unread'] > 0) Badge(label: Text('${c['unread']}'), backgroundColor: h.strong),
                              ])),
                      ]),
      );
}

class ChatPage extends StatefulWidget {
  const ChatPage(this.h, this.person, {super.key});
  final Hub h;
  final Json person;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with Every {
  final text = TextEditingController();
  final Map<int, Json> all = {};
  int read = 0;
  bool loaded = false, busy = false;

  Hub get h => widget.h;

  @override
  void initState() {
    super.initState();
    every(const Duration(seconds: 3), load);
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final after = all.keys.fold(0, (a, b) => a > b ? a : b);
    final r = await h.get('chats/${widget.person['id']}', {'after': after});
    if (!mounted) return;
    setState(() {
      loaded = true;
      read = r['read_to'];
      for (final m in Hub.list(r['data'])) {
        all[m['id']] = m;
      }
    });
  }

  Future<void> send() async {
    final t = text.text.trim();
    if (t.isEmpty || busy) return;
    setState(() => busy = true);
    // Kept in the field until the server has it.
    final r = await Hub.attempt(context, () => h.post('chats/${widget.person['id']}', {'text': t}));
    if (!mounted) return;
    if (r != null) text.clear();
    setState(() => busy = false);
    // Loading from the last known message also brings what arrived in between.
    try {
      await load();
    } on HubError catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final rows = all.values.toList()..sort((a, b) => (b['id'] as int) - (a['id'] as int));
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Row(children: [face(h, widget.person, r: 18), const SizedBox(width: 10), Flexible(child: Text('${widget.person['name']}', overflow: TextOverflow.ellipsis))])),
      body: Column(children: [
        Expanded(
          child: !loaded
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(14),
                  itemCount: rows.length,
                  itemBuilder: (_, n) {
                    final m = rows[n], mine = m['mine'] == true;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.fromLTRB(14, 9, 12, 7),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .76),
                        decoration: BoxDecoration(
                            color: mine ? h.strong : h.card,
                            borderRadius: BorderRadius.only(topLeft: const Radius.circular(18), topRight: const Radius.circular(18), bottomLeft: Radius.circular(mine ? 18 : 4), bottomRight: Radius.circular(mine ? 4 : 18))),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('${m['text']}', style: TextStyle(fontSize: 16, color: mine ? Hub.on(h.strong) : h.text)),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(clock(at(m['at'])!), style: TextStyle(fontSize: 11, color: (mine ? Hub.on(h.strong) : h.text).withOpacity(.6))),
                            if (mine) Icon(m['id'] <= read ? Icons.done_all : Icons.done, size: 15, color: Hub.on(h.strong).withOpacity(.8)),
                          ]),
                        ]),
                      ),
                    );
                  }),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
            child: Row(children: [
              Expanded(child: TextField(controller: text, minLines: 1, maxLines: 5, decoration: const InputDecoration(hintText: 'Message'))),
              IconButton.filled(tooltip: 'Send', onPressed: busy ? null : send, icon: const Icon(Icons.send)),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ---- calls ----

class CallsTab extends StatefulWidget {
  const CallsTab(this.h, {super.key});
  final Hub h;

  @override
  State<CallsTab> createState() => _CallsTabState();
}

class _CallsTabState extends State<CallsTab> with Every {
  List<Json>? rows;
  bool inCall = false;
  Hub get h => widget.h;

  @override
  void initState() {
    super.initState();
    every(const Duration(seconds: 3), load);
  }

  Future<void> load() async {
    if (h.user == null || inCall) return;
    final r = await h.get('calls');
    if (!mounted || inCall) return;
    setState(() => rows = Hub.list(r['data']));
    if (r['incoming'] != null) await open(CallPage(h, Json.from(Safe.map(r['incoming']['person'])), video: r['incoming']['video'] == true, incoming: Json.from(r['incoming'])));
  }

  Future<void> open(CallPage page) async {
    inCall = true;
    await h.open(context, page);
    inCall = false;
  }

  Future<void> call(Json p, bool video) async {
    if (!await h.ready(context) || !mounted) return;
    await open(CallPage(h, p, video: video));
    load().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
            heroTag: null,
            onPressed: () async {
              final p = await findPerson(context, h);
              if (p != null) call(p, true);
            },
            icon: const Icon(Icons.video_call),
            label: const Text('New call')),
        body: h.user == null
            ? Empty(h, 'Login to call other people', icon: Icons.video_call, action: 'Login', onAction: () => h.ready(context))
            : rows == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 90), children: [
                    Text('While this page is open you can be called.', textAlign: TextAlign.center, style: TextStyle(color: h.faint)),
                    const SizedBox(height: 12),
                    if (rows!.isEmpty) Empty(h, '${h.info['tagline']}', icon: Icons.video_call),
                    for (final c in rows!)
                      Box(h,
                          child: Row(children: [
                            face(h, Json.from(c['person'])),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${c['person']['name']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              Row(children: [
                                Icon(c['status'] == 'missed' || c['status'] == 'declined' ? Icons.call_missed : c['outgoing'] == true ? Icons.call_made : Icons.call_received, size: 15, color: c['status'] == 'ended' ? h.strong : const Color(0xFFFF6B6B)),
                                Flexible(child: Text(' ${c['at']}${c['seconds'] > 0 ? '  ${c['seconds'] ~/ 60}:${'${c['seconds'] % 60}'.padLeft(2, '0')}' : ''}', style: TextStyle(fontSize: 12.5, color: h.faint))),
                              ]),
                            ])),
                            IconButton(tooltip: 'Voice call', onPressed: () => call(Json.from(c['person']), false), icon: Icon(Icons.call, color: h.strong)),
                            IconButton(tooltip: 'Video call', onPressed: () => call(Json.from(c['person']), true), icon: Icon(Icons.videocam, color: h.strong)),
                          ])),
                  ]),
      );
}

/// Picture and sound go straight from phone to phone (WebRTC); our server only introduces the two.
class CallPage extends StatefulWidget {
  const CallPage(this.h, this.person, {super.key, required this.video, this.incoming});
  final Hub h;
  final Json person;
  final bool video;
  final Json? incoming;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  final mine = RTCVideoRenderer(), other = RTCVideoRenderer();
  RTCPeerConnection? pc;
  MediaStream? stream;
  Timer? poll, clockTimer;
  int? id;
  int seconds = 0;
  bool started = false, connected = false, closed = false, mute = false, dark = false, asking = false;
  String state = '';

  Hub get h => widget.h;

  @override
  void initState() {
    super.initState();
    id = widget.incoming?['id'];
    if (widget.incoming == null) {
      state = 'Calling...';
      start();
    } else {
      state = widget.video ? 'Video call' : 'Voice call';
      watch();
    }
  }

  void watch() => poll = Timer.periodic(const Duration(seconds: 2), (_) async {
        if (id == null || closed || asking) return;
        asking = true;
        try {
          final c = Json.from((await h.get('calls/$id'))['data']);
          if (closed) return;
          if (const ['ended', 'declined', 'missed'].contains(c['status'])) {
            return leave(tell: c['status'] == 'declined' ? 'The call was declined' : c['status'] == 'missed' && widget.incoming == null ? 'No answer' : 'The call has ended', send: false);
          }
          if (c['answer'] != null && pc != null && (await pc!.getRemoteDescription()) == null) {
            await pc!.setRemoteDescription(_description('${c['answer']}'));
            if (mounted) setState(() => state = 'Connecting...');
          }
        } on HubError catch (_) {
        } finally {
          asking = false;
        }
      });

  static RTCSessionDescription _description(String s) {
    final d = jsonDecode(s);
    return RTCSessionDescription(d['sdp'], d['type']);
  }

  /// Camera, microphone and the connection, with every way to reach this phone already in the description.
  Future<String> prepare() async {
    await [Permission.microphone, if (widget.video) Permission.camera].request();
    await mine.initialize();
    await other.initialize();
    stream = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': widget.video ? {'facingMode': 'user'} : false});
    mine.srcObject = stream;
    pc = await createPeerConnection({
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'}
      ],
      'sdpSemantics': 'unified-plan',
    });
    for (final t in stream!.getTracks()) {
      await pc!.addTrack(t, stream!);
    }
    pc!.onTrack = (e) {
      if (e.streams.isNotEmpty && mounted) setState(() => other.srcObject = e.streams.first);
    };
    pc!.onConnectionState = (s) {
      if (!mounted || closed) return;
      if (s == RTCPeerConnectionState.RTCPeerConnectionStateConnected && !connected) {
        setState(() => connected = true);
        clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() => seconds++) : null);
      } else if (s == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        leave(tell: 'The connection was lost');
      }
    };
    final ready = Completer<void>();
    pc!.onIceGatheringState = (s) {
      if (s == RTCIceGatheringState.RTCIceGatheringStateComplete && !ready.isCompleted) ready.complete();
    };
    if (widget.incoming != null) await pc!.setRemoteDescription(_description('${widget.incoming!['offer']}'));
    await pc!.setLocalDescription(widget.incoming == null ? await pc!.createOffer() : await pc!.createAnswer());
    await ready.future.timeout(const Duration(seconds: 4), onTimeout: () {});
    final d = await pc!.getLocalDescription();
    return jsonEncode({'sdp': d!.sdp, 'type': d.type});
  }

  Future<void> start() async {
    setState(() {
      started = true;
      if (widget.incoming != null) state = 'Connecting...';
    });
    try {
      final d = await prepare();
      if (closed) return;
      if (widget.incoming == null) {
        final r = await h.post('calls', {'user_id': widget.person['id'], 'video': widget.video, 'offer': d});
        id = r['data']['id'];
        // Hung up while the call was being placed.
        if (closed) return await h.post('calls/$id/end').then((_) {});
        if (mounted) setState(() => state = 'Ringing...');
        watch();
      } else {
        await h.post('calls/$id/answer', {'answer': d});
      }
    } on HubError catch (e) {
      leave(tell: e.message);
    } catch (_) {
      leave(tell: 'The camera or microphone could not be used. Please allow them in the settings of the phone.');
    }
  }

  Future<void> leave({String? tell, bool send = true}) async {
    if (closed) return;
    closed = true;
    poll?.cancel();
    clockTimer?.cancel();
    if (send && id != null) h.post('calls/$id/end').then((_) {}, onError: (_) {});
    if (!mounted) return;
    if (tell != null) await Hub.tell(context, tell);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    closed = true;
    poll?.cancel();
    clockTimer?.cancel();
    for (final t in stream?.getTracks() ?? <MediaStreamTrack>[]) {
      t.stop();
    }
    stream?.dispose();
    pc?.close();
    if (started) {
      mine.srcObject = null;
      other.srcObject = null;
      mine.dispose();
      other.dispose();
    }
    super.dispose();
  }

  Widget button(IconData icon, String name, Color c, VoidCallback f) => IconButton(
      tooltip: name, onPressed: f, iconSize: 30, padding: const EdgeInsets.all(17), style: IconButton.styleFrom(backgroundColor: c, foregroundColor: Colors.white), icon: Icon(icon));

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (did, _) => did ? null : leave(),
        child: Scaffold(
          backgroundColor: h.page,
          body: Stack(fit: StackFit.expand, children: [
            if (connected && widget.video) RTCVideoView(other, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
            if (!connected || !widget.video)
              Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                face(h, widget.person, r: 60),
                const SizedBox(height: 18),
                Text('${widget.person['name']}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(connected ? 'Connected' : state, style: TextStyle(color: h.faint)),
              ])),
            if (stream != null && widget.video)
              Positioned(right: 16, top: 60, child: ClipPath(clipper: const CutCardClipper(cut: 16), child: SizedBox(width: 104, height: 150, child: RTCVideoView(mine, mirror: true, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)))),
            if (connected) Positioned(left: 20, top: 66, child: Tag('${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}', Colors.black54, solid: true)),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    if (widget.incoming != null && !started) ...[
                      button(Icons.call_end, 'Decline', Colors.red, leave),
                      button(widget.video ? Icons.videocam : Icons.call, 'Answer', Colors.green, start),
                    ] else ...[
                      button(mute ? Icons.mic_off : Icons.mic, 'Microphone', Colors.black45, () {
                        setState(() => mute = !mute);
                        for (final t in stream?.getAudioTracks() ?? <MediaStreamTrack>[]) {
                          t.enabled = !mute;
                        }
                      }),
                      button(Icons.call_end, 'Hang up', Colors.red, leave),
                      if (widget.video)
                        button(dark ? Icons.videocam_off : Icons.videocam, 'Camera', Colors.black45, () {
                          setState(() => dark = !dark);
                          for (final t in stream?.getVideoTracks() ?? <MediaStreamTrack>[]) {
                            t.enabled = !dark;
                          }
                        }),
                      if (widget.video)
                        button(Icons.cameraswitch, 'Other camera', Colors.black45, () {
                          final t = stream?.getVideoTracks().firstOrNull;
                          if (t != null) Helper.switchCamera(t);
                        }),
                    ],
                  ]),
                ),
              ),
            ),
          ]),
        ),
      );
}
