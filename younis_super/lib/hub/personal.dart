import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fuodz/hub/catalog.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/order.dart';
import 'package:fuodz/hub/orders.dart';
import 'package:fuodz/hub/play.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Lists only the user can see. Without an account it shows the button to get one.
class KeptPage extends StatefulWidget {
  const KeptPage(this.h, this.builder, {super.key, this.add, this.addText = 'Add'});
  final Hub h;
  final Widget Function(BuildContext, List<Json> rows, Json all, Future<void> Function() again) builder;
  final Future<void> Function(BuildContext, Future<void> Function() again)? add;
  final String addText;

  @override
  State<KeptPage> createState() => _KeptPageState();
}

class _KeptPageState extends State<KeptPage> {
  final loader = GlobalKey<LoaderState<Json>>();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: widget.add == null
            ? null
            : FloatingActionButton.extended(
                heroTag: null,
                onPressed: () async {
                  if (!await widget.h.ready(context) || !context.mounted) return;
                  await widget.add!(context, () async => loader.currentState?.again());
                },
                icon: const Icon(Icons.add),
                label: Text(widget.addText)),
        body: Loader<Json>(widget.h, key: loader, load: () => widget.h.get('kept'), builder: (c, d, again) => widget.builder(c, Hub.list(d['data']), d, again)),
      );
}

Future<bool> keep(BuildContext context, Hub h, Json body, {int? id, File? file}) async =>
    await Hub.attempt(context, () => h.post(id == null ? 'kept' : 'kept/$id', body, {'file': file})) != null;

Future<bool> drop(BuildContext context, Hub h, Json e) async =>
    await Hub.ask(context, 'Delete "${e['title']}"?') && context.mounted && await Hub.attempt(context, () => h.delete('kept/${e['id']}')) != null;

const _pad = EdgeInsets.fromLTRB(16, 8, 16, 90);

// ---- tasks ----

class TasksTab extends StatefulWidget {
  const TasksTab(this.h, {super.key});
  final Hub h;

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  String? list;

  List<String> get lists => [for (final l in widget.h.config['lists'] as List? ?? ['My list']) '$l'];

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    return KeptPage(h, addText: 'New task', add: (c, again) async {
      if (await h.sheet<bool>(c, _TaskForm(h, lists, null, list)) == true) again();
    }, (context, all, _, again) {
      final rows = [for (final e in all) if (list == null || e['data']['list'] == list) e]
        ..sort((a, b) {
          final x = (a['status'] == 'done' ? 1 : 0) - (b['status'] == 'done' ? 1 : 0);
          if (x != 0) return x;
          final p = (int.tryParse('${b['data']['priority']}') ?? 0) - (int.tryParse('${a['data']['priority']}') ?? 0);
          return p != 0 ? p : '${a['ends_at'] ?? '9'}'.compareTo('${b['ends_at'] ?? '9'}');
        });
      final done = rows.where((e) => e['status'] == 'done').length;
      return ListView(padding: _pad, children: [
        Box(h,
            color: h.color,
            pad: 20,
            child: Row(children: [
              Expanded(child: Text(rows.isEmpty ? '${h.info['tagline']}' : '$done of ${rows.length} done', style: TextStyle(color: Hub.on(h.color), fontSize: 21, fontWeight: FontWeight.w800))),
              SizedBox(width: 46, height: 46, child: CircularProgressIndicator(value: rows.isEmpty ? 0 : done / rows.length, strokeWidth: 6, color: Colors.white, backgroundColor: Colors.white24)),
            ])),
        Wrap(spacing: 8, children: [
          for (final l in [null, ...lists]) ChoiceChip(label: Text(l ?? 'All'), selected: list == l, onSelected: (_) => setState(() => list = l)),
        ]),
        const SizedBox(height: 10),
        if (rows.isEmpty) Empty(h, 'Nothing to do. Enjoy it!', icon: Icons.task_alt),
        for (final e in rows)
          Builder(builder: (context) {
            final due = at(e['ends_at']);
            final off = e['status'] == 'done';
            final late = !off && due != null && due.isBefore(DateTime.now());
            return Box(h,
                pad: 6,
                onTap: () async {
                  if (await h.sheet<bool>(context, _TaskForm(h, lists, e, null)) == true) again();
                },
                child: Row(children: [
                  Checkbox(
                      value: off,
                      onChanged: (v) async {
                        if (await keep(context, h, {'title': e['title'], 'data': e['data'], 'ends_at': e['ends_at'], 'status': v! ? 'done' : 'pending'}, id: e['id'])) again();
                      }),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${e['title']}', style: TextStyle(fontWeight: FontWeight.w600, decoration: off ? TextDecoration.lineThrough : null, color: off ? h.faint : null)),
                    Text('${e['data']['list'] ?? ''}${due == null ? '' : '  ${dayTime(due)}'}', style: TextStyle(fontSize: 12.5, color: late ? h.accent : h.faint)),
                  ])),
                  if ('${e['data']['priority']}' == '2') Icon(Icons.flag, color: h.accent),
                  IconButton(
                      tooltip: 'Delete',
                      onPressed: () async {
                        if (await drop(context, h, e)) again();
                      },
                      icon: const Icon(Icons.close, size: 18)),
                ]));
          }),
      ]);
    });
  }
}

class _TaskForm extends StatefulWidget {
  const _TaskForm(this.h, this.lists, this.e, this.list);
  final Hub h;
  final List<String> lists;
  final Json? e;
  final String? list;

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  late final title = TextEditingController(text: '${widget.e?['title'] ?? ''}');
  late String list = '${widget.e?['data']['list'] ?? widget.list ?? widget.lists.first}';
  late DateTime? due = at(widget.e?['ends_at']);
  late bool high = '${widget.e?['data']['priority']}' == '2';

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(controller: title, autofocus: widget.e == null, decoration: const InputDecoration(labelText: 'What do you want to do?')),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [for (final l in widget.lists) ChoiceChip(label: Text(l), selected: list == l, onSelected: (_) => setState(() => list = l))]),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Important'), value: high, onChanged: (v) => setState(() => high = v)),
        OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(context: context, initialDate: due != null && due!.isAfter(now) ? due : now, firstDate: DateTime(now.year, now.month, now.day), lastDate: now.add(const Duration(days: 1000)));
              if (d == null || !context.mounted) return;
              final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(due ?? now.add(const Duration(hours: 1))));
              if (t != null && mounted) setState(() => due = DateTime(d.year, d.month, d.day, t.hour, t.minute));
            },
            icon: const Icon(Icons.event),
            label: Text(due == null ? 'Until when? (optional)' : dayTime(due!))),
        const SizedBox(height: 14),
        FilledButton(
            onPressed: () async {
              if (title.text.trim().isEmpty) return;
              final ok = await keep(context, widget.h, {
                'title': title.text.trim(),
                'data': {'list': list, 'priority': high ? 2 : 1},
                'ends_at': due?.toIso8601String().substring(0, 19),
                'status': widget.e?['status'] ?? 'pending',
              }, id: widget.e?['id']);
              if (ok && context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save')),
      ]);
}

// ---- notes ----

class NotesTab extends StatefulWidget {
  const NotesTab(this.h, {super.key});
  final Hub h;

  static const colors = [Color(0xFF212122), Color(0xFF3A3420), Color(0xFF40282A), Color(0xFF20382C), Color(0xFF203247), Color(0xFF322A45)];
  static Color of(Json e) => colors[(int.tryParse('${e['data']['color']}') ?? 1).clamp(0, 5)];

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    return KeptPage(h, addText: 'New note', add: (c, again) async {
      await h.open(c, _NotePage(h, null));
      again();
    }, (context, all, _, again) {
      final rows = [for (final e in all) if ('${e['title']} ${e['data']['text']}'.toLowerCase().contains(q.toLowerCase())) e]
        ..sort((a, b) => (b['data']['pinned'] == true ? 1 : 0) - (a['data']['pinned'] == true ? 1 : 0));
      Widget note(Json e) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: NotesTab.of(e),
              shape: SuperLook.cardShape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () async {
                  await h.open(context, _NotePage(h, e));
                  again();
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Text('${e['title']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16))),
                      if (e['data']['pinned'] == true) const Icon(Icons.push_pin, size: 16, color: Colors.white70),
                    ]),
                    const SizedBox(height: 4),
                    Text('${e['data']['text'] ?? ''}', maxLines: 7, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 6),
                    Text(dayTime(at(e['updated_at'])!), style: const TextStyle(fontSize: 11, color: Colors.white60)),
                  ]),
                ),
              ),
            ),
          );
      return ListView(padding: _pad, children: [
        TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(hintText: 'Search my notes', contentPadding: EdgeInsets.symmetric(vertical: 13), prefixIcon: Icon(Icons.search))),
        const SizedBox(height: 14),
        if (rows.isEmpty) Empty(h, q.isEmpty ? '${h.info['tagline']}' : 'Nothing found', icon: Icons.sticky_note_2_outlined),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final k in [0, 1]) ...[
            if (k == 1) const SizedBox(width: 12),
            Expanded(child: Column(children: [for (final (n, e) in rows.indexed) if (n % 2 == k) note(e)])),
          ]
        ]),
      ]);
    });
  }
}

class _NotePage extends StatefulWidget {
  const _NotePage(this.h, this.e);
  final Hub h;
  final Json? e;

  @override
  State<_NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<_NotePage> {
  late final title = TextEditingController(text: '${widget.e?['title'] ?? ''}');
  late final text = TextEditingController(text: '${widget.e?['data']['text'] ?? ''}');
  late int color = int.tryParse('${widget.e?['data']['color'] ?? 1}') ?? 1;
  late bool pinned = widget.e?['data']['pinned'] == true;
  bool busy = false;

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final t = title.text.trim(), b = text.text.trim();
    if (t.isEmpty && b.isEmpty) return Navigator.pop(context);
    setState(() => busy = true);
    final name = t.isEmpty ? b.split('\n').first : t;
    final ok = await keep(context, widget.h, {'title': name.length > 100 ? name.substring(0, 100) : name, 'data': {'text': b, 'color': color, 'pinned': pinned}}, id: widget.e?['id']);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) Navigator.pop(context);
  }

  Future<void> leave() async {
    final changed = title.text != '${widget.e?['title'] ?? ''}' || text.text != '${widget.e?['data']['text'] ?? ''}';
    if (!changed || await Hub.ask(context, 'Leave without saving?') && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (did, _) => did ? null : leave(),
        child: Scaffold(
          backgroundColor: NotesTab.colors[color],
          appBar: AppBar(backgroundColor: NotesTab.colors[color], actions: [
            IconButton(tooltip: 'Pin', onPressed: () => setState(() => pinned = !pinned), icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined)),
            if (widget.e != null)
              IconButton(
                  tooltip: 'Delete',
                  onPressed: () async {
                    if (await drop(context, widget.h, widget.e!) && context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.delete_outline)),
            TextButton(onPressed: busy ? null : save, child: const Text('Save')),
          ]),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [
              TextField(controller: title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white), decoration: const InputDecoration(hintText: 'Title', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none)),
              Expanded(child: TextField(controller: text, expands: true, maxLines: null, textAlignVertical: TextAlignVertical.top, style: const TextStyle(fontSize: 17, height: 1.5, color: Colors.white), decoration: const InputDecoration(hintText: 'Write here', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none))),
              SafeArea(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (final (n, c) in NotesTab.colors.indexed)
                    IconButton(tooltip: 'Colour ${n + 1}', onPressed: () => setState(() => color = n), icon: CircleAvatar(radius: 14, backgroundColor: Colors.white54, child: CircleAvatar(radius: 13, backgroundColor: c, child: n == color ? const Icon(Icons.check, size: 16, color: Colors.white) : null))),
                ]),
              ),
            ]),
          ),
        ),
      );
}

// ---- files ----

String size(num b) => b > 1048576 ? '${(b / 1048576).toStringAsFixed(1)} MB' : '${(b / 1024).ceil()} KB';

class FilesTab extends StatefulWidget {
  const FilesTab(this.h, {super.key});
  final Hub h;

  @override
  State<FilesTab> createState() => _FilesTabState();
}

class _FilesTabState extends State<FilesTab> {
  String? folder;
  List<String> get folders => [for (final f in widget.h.config['folders'] as List? ?? ['Files']) '$f'];

  IconData icon(String mime) => mime.startsWith('image')
      ? Icons.image_outlined
      : mime.contains('pdf')
          ? Icons.picture_as_pdf_outlined
          : mime.startsWith('audio')
              ? Icons.audiotrack
              : mime.startsWith('video')
                  ? Icons.movie_outlined
                  : Icons.insert_drive_file_outlined;

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    return KeptPage(h, addText: 'Upload', add: (c, again) async {
      final f = await pickFile();
      if (f == null || !c.mounted) return;
      if (await f.length() > 10 * 1024 * 1024) {
        if (c.mounted) Hub.tell(c, 'A file can have up to 10 MB');
        return;
      }
      if (!c.mounted) return;
      Hub.say(c, 'Uploading...');
      if (await keep(c, h, {'title': f.path.split('/').last, 'data': {'folder': folder ?? folders.first}}, file: f)) {
        if (c.mounted) Hub.say(c, 'Uploaded');
        again();
      }
    }, (context, rows, all, again) {
      final used = Hub.number(all['used']), space = Hub.number(all['space']);
      final shown = [for (final e in rows) if (e['data']['folder'] == folder) e];
      return ListView(padding: _pad, children: [
        Box(h,
            pad: 18,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${size(used)} of ${size(space)} used', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: space == 0 ? 0 : used / space, minHeight: 10, color: h.accent, borderRadius: BorderRadius.circular(8)),
            ])),
        if (folder == null)
          Wrap(spacing: 12, runSpacing: 12, children: [
            for (final f in folders)
              SizedBox(
                width: (MediaQuery.of(context).size.width - 44) / 2,
                child: Box(h,
                    margin: EdgeInsets.zero,
                    onTap: () => setState(() => folder = f),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.folder, size: 52, color: h.accent),
                      Text(f, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${rows.where((e) => e['data']['folder'] == f).length} files', style: TextStyle(color: h.faint)),
                    ])),
              ),
          ])
        else ...[
          TextButton.icon(onPressed: () => setState(() => folder = null), icon: const Icon(Icons.arrow_back), label: Align(alignment: Alignment.centerLeft, child: Text(folder!))),
          if (shown.isEmpty) Empty(h, 'This folder is empty', icon: Icons.folder_open),
          for (final e in shown)
            Box(h,
                onTap: () => openFile(context, h, e),
                child: Row(children: [
                  Icon(icon('${e['data']['mime']}'), color: h.strong, size: 32),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${e['title']}', maxLines: 1, overflow: TextOverflow.ellipsis), Text('${size(e['file_size'])}  ${dayTime(at(e['created_at'])!)}', style: TextStyle(fontSize: 12, color: h.faint))])),
                  IconButton(
                      tooltip: 'Delete',
                      onPressed: () async {
                        if (await drop(context, h, e)) again();
                      },
                      icon: const Icon(Icons.delete_outline)),
                ])),
        ],
      ]);
    });
  }
}

// ---- health records ----

class HealthTab extends StatefulWidget {
  const HealthTab(this.h, {super.key});
  final Hub h;

  static const kinds = {
    'report': (Icons.description_outlined, 'Report'),
    'medicine': (Icons.medication_outlined, 'Medicine'),
    'pressure': (Icons.monitor_heart_outlined, 'Blood pressure'),
    'sugar': (Icons.bloodtype_outlined, 'Blood sugar'),
    'weight': (Icons.monitor_weight_outlined, 'Weight'),
    'allergy': (Icons.warning_amber, 'Allergy'),
  };

  @override
  State<HealthTab> createState() => _HealthTabState();
}

class _HealthTabState extends State<HealthTab> {
  String? kind;

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    return KeptPage(h, add: (c, again) async {
      if (await h.sheet<bool>(c, _HealthForm(h, kind ?? 'report')) == true) again();
    }, (context, rows, _, again) {
      final shown = [for (final e in rows) if (kind == null || e['data']['kind'] == kind) e];
      return ListView(padding: _pad, children: [
        SizedBox(
          height: 104,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final e in HealthTab.kinds.entries)
              Padding(
                padding: const EdgeInsets.only(right: 10, bottom: 10),
                child: Material(
                  color: kind == e.key ? h.strong : h.card,
                  shape: SuperLook.smallShape,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => kind = kind == e.key ? null : e.key),
                    child: SizedBox(
                        width: 104,
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(e.value.$1, color: kind == e.key ? Hub.on(h.strong) : h.strong),
                          const SizedBox(height: 6),
                          Text(e.value.$2, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: kind == e.key ? Hub.on(h.strong) : h.text)),
                        ])),
                  ),
                ),
              ),
          ]),
        ),
        if (shown.isEmpty) Empty(h, '${h.info['tagline']}. Only you can see it.', icon: Icons.folder_shared_outlined),
        for (final e in shown)
          Box(h,
              onTap: e['has_file'] == true ? () => openFile(context, h, e) : null,
              child: Row(children: [
                Icon((HealthTab.kinds[e['data']['kind']] ?? HealthTab.kinds['report']!).$1, color: h.strong, size: 30),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${e['title']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  if ('${e['data']['value'] ?? ''}'.isNotEmpty) Text('${e['data']['value']}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: h.strong)),
                  if ('${e['data']['note'] ?? ''}'.isNotEmpty) Text('${e['data']['note']}'),
                  Text('${dayTime(at(e['created_at'])!)}${e['has_file'] == true ? '  tap to open the paper' : ''}', style: TextStyle(fontSize: 12, color: h.faint)),
                ])),
                IconButton(
                    tooltip: 'Delete',
                    onPressed: () async {
                      if (await drop(context, h, e)) again();
                    },
                    icon: const Icon(Icons.delete_outline)),
              ])),
      ]);
    });
  }
}

class _HealthForm extends StatefulWidget {
  const _HealthForm(this.h, this.kind);
  final Hub h;
  final String kind;

  @override
  State<_HealthForm> createState() => _HealthFormState();
}

class _HealthFormState extends State<_HealthForm> {
  final title = TextEditingController(), value = TextEditingController(), note = TextEditingController();
  late String kind = widget.kind;
  File? file;
  bool busy = false;

  @override
  void dispose() {
    title.dispose();
    value.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hint = const {'pressure': 'Value, for example 120/80', 'sugar': 'Value in mg/dl', 'weight': 'Weight in kg', 'medicine': 'Dose, for example 1 tablet in the morning'}[kind];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, children: [for (final e in HealthTab.kinds.entries) ChoiceChip(label: Text(e.value.$2), selected: kind == e.key, onSelected: (_) => setState(() => kind = e.key))]),
      const SizedBox(height: 12),
      TextField(controller: title, decoration: const InputDecoration(labelText: 'Name (optional)')),
      if (hint != null) Padding(padding: const EdgeInsets.only(top: 12), child: TextField(controller: value, decoration: InputDecoration(labelText: hint))),
      const SizedBox(height: 12),
      TextField(controller: note, maxLines: 3, decoration: const InputDecoration(labelText: 'Note')),
      const SizedBox(height: 12),
      OutlinedButton.icon(
          onPressed: () async {
            final f = await pickPhoto();
            if (f != null && mounted) setState(() => file = f);
          },
          icon: Icon(file == null ? Icons.add_a_photo_outlined : Icons.check),
          label: Text(file == null ? 'Add a photo of the paper' : 'Photo added')),
      const SizedBox(height: 14),
      FilledButton(
          onPressed: busy
              ? null
              : () async {
                  if (hint != null && kind != 'medicine' && value.text.trim().isEmpty) return Hub.tell(context, 'Please type the value');
                  setState(() => busy = true);
                  final t = title.text.trim();
                  final ok = await keep(context, widget.h, {'title': t.isEmpty ? HealthTab.kinds[kind]!.$2 : t, 'data': {'kind': kind, 'value': value.text.trim(), 'note': note.text.trim()}}, file: file);
                  if (!context.mounted) return;
                  setState(() => busy = false);
                  if (ok) Navigator.pop(context, true);
                },
          child: const Text('Save')),
    ]);
  }
}

// ---- mood ----

class MoodTab extends StatelessWidget {
  const MoodTab(this.h, {super.key});
  final Hub h;

  static const faces = [('😞', 'Bad'), ('😕', 'Low'), ('😐', 'Okay'), ('🙂', 'Good'), ('😄', 'Great')];

  int score(Json e) => (int.tryParse('${e['data']['score']}') ?? 3).clamp(1, 5);

  Future<void> add(BuildContext context, int n, Future<void> Function() again) async {
    if (!await h.ready(context) || !context.mounted) return;
    final note = TextEditingController();
    final ok = await h.sheet<bool>(
        context,
        Builder(
            builder: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(faces[n - 1].$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 60)),
                  TextField(controller: note, maxLines: 4, decoration: const InputDecoration(labelText: 'What is on your mind? (optional)')),
                  const SizedBox(height: 14),
                  FilledButton(
                      onPressed: () async {
                        if (await keep(c, h, {'title': faces[n - 1].$2, 'data': {'score': n, 'note': note.text.trim()}}) && c.mounted) Navigator.pop(c, true);
                      },
                      child: const Text('Save')),
                ])));
    if (ok == true) again();
  }

  @override
  Widget build(BuildContext context) => KeptPage(h, (context, rows, _, again) {
        final last = rows.take(14).toList().reversed.toList();
        return ListView(padding: _pad, children: [
          Text('${h.info['tagline']}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for (final (n, f) in faces.indexed)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => add(context, n + 1, again),
                child: Padding(padding: const EdgeInsets.all(8), child: Column(children: [Text(f.$1, style: const TextStyle(fontSize: 38)), Text(f.$2, style: TextStyle(fontSize: 12, color: h.faint))])),
              ),
          ]),
          if (last.length > 1) ...[
            const Heading('Your last days'),
            Box(h,
                child: SizedBox(
                  height: 120,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (final e in last)
                      Expanded(
                          child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Container(height: score(e) * 22, decoration: ShapeDecoration(color: Color.lerp(h.color, h.accent, score(e) / 5), shape: CutBorder(cut: 9))))),
                  ]),
                )),
          ],
          const SizedBox(height: 12),
          for (final e in rows)
            Box(h,
                child: Row(children: [
                  Text(faces[score(e) - 1].$1, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(dayTime(at(e['created_at'])!), style: TextStyle(fontSize: 12.5, color: h.faint)), if ('${e['data']['note'] ?? ''}'.isNotEmpty) Text('${e['data']['note']}')])),
                  IconButton(
                      tooltip: 'Delete',
                      onPressed: () async {
                        if (await drop(context, h, e)) again();
                      },
                      icon: const Icon(Icons.close, size: 18)),
                ])),
        ]);
      });
}

// ---- translator ----

class TranslateTab extends StatefulWidget {
  const TranslateTab(this.h, {super.key});
  final Hub h;

  static const languages = {
    'en': 'English', 'ur': 'Urdu', 'ar': 'Arabic', 'hi': 'Hindi', 'pa': 'Punjabi', 'fa': 'Persian', 'tr': 'Turkish', 'es': 'Spanish', 'fr': 'French', 'de': 'German',
    'it': 'Italian', 'pt': 'Portuguese', 'ru': 'Russian', 'zh': 'Chinese', 'ja': 'Japanese', 'ko': 'Korean', 'id': 'Indonesian', 'bn': 'Bengali',
  };

  @override
  State<TranslateTab> createState() => _TranslateTabState();
}

class _TranslateTabState extends State<TranslateTab> {
  final text = TextEditingController();
  final tts = FlutterTts();
  String from = 'en', to = 'ur';
  String? result;
  bool busy = false;
  int saved = 0;

  Hub get h => widget.h;

  @override
  void dispose() {
    text.dispose();
    tts.stop();
    super.dispose();
  }

  Future<void> go() async {
    if (text.text.trim().isEmpty) return;
    if (!await h.ready(context) || !mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    final r = await Hub.attempt(context, () => h.post('translate', {'text': text.text.trim(), 'from': from, 'to': to}));
    if (mounted) {
      setState(() {
        busy = false;
        if (r != null) result = '${r['text']}';
      });
    }
  }

  Widget pick(String value, ValueChanged<String> set) => Expanded(
        child: DropdownButtonFormField<String>(
            key: ValueKey(value),
            value: value,
            isExpanded: true,
            dropdownColor: h.card,
            items: [for (final e in TranslateTab.languages.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) => setState(() {
                  // The same language on both sides makes no sense: swap instead.
                  if (v == from || v == to) {
                    final x = from;
                    from = to;
                    to = x;
                  } else {
                    set(v!);
                  }
                  result = null;
                })),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          pick(from, (v) => from = v),
          IconButton(
              tooltip: 'Swap',
              onPressed: () => setState(() {
                    final x = from;
                    from = to;
                    to = x;
                    if (result != null) text.text = result!;
                    result = null;
                  }),
              icon: const Icon(Icons.swap_horiz)),
          pick(to, (v) => to = v),
        ]),
        const SizedBox(height: 12),
        TextField(controller: text, minLines: 4, maxLines: 8, maxLength: 450, decoration: const InputDecoration(hintText: 'Type here')),
        FilledButton(onPressed: busy ? null : go, child: Text(busy ? 'Please wait...' : 'Translate')),
        Padding(padding: const EdgeInsets.only(top: 8), child: Text('Your text goes to the free service MyMemory. Please do not type secrets.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: h.faint))),
        if (result != null) ...[
          AnswerBox(h, result!),
          Row(children: [
            Expanded(
                child: OutlinedButton.icon(
                    onPressed: () async {
                      await tts.setLanguage(to);
                      await tts.speak(result!);
                    },
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Listen'))),
            const SizedBox(width: 12),
            Expanded(
                child: OutlinedButton.icon(
                    onPressed: () async {
                      final t = text.text.trim();
                      if (await keep(context, h, {'title': t.length > 200 ? t.substring(0, 200) : t, 'data': {'text': result, 'from': from, 'to': to}})) setState(() => saved++);
                    },
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Keep'))),
          ]),
        ],
        if (h.member != null) ...[
          const Heading('My phrases'),
          SizedBox(
            height: 320,
            child: Loader<List<Json>>(h,
                key: ValueKey(saved),
                load: () => loadList(h, 'kept'),
                builder: (context, rows, again) => ListView(children: [
                      if (rows.isEmpty) Text('Nothing kept yet.', style: TextStyle(color: h.faint)),
                      for (final e in rows)
                        Box(h,
                            child: Row(children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${e['title']}'), Text('${e['data']['text']}', style: TextStyle(fontWeight: FontWeight.w700, color: h.strong))])),
                              IconButton(
                                  tooltip: 'Delete',
                                  onPressed: () async {
                                    if (await drop(context, h, e)) again();
                                  },
                                  icon: const Icon(Icons.close, size: 18)),
                            ])),
                    ])),
          ),
        ],
      ]);
}

// ---- AI answers the user got before ----

class AnswersTab extends StatelessWidget {
  const AnswersTab(this.h, {super.key});
  final Hub h;

  @override
  Widget build(BuildContext context) => KeptPage(
      h,
      (context, rows, _, again) => ListView(padding: _pad, children: [
            if (rows.isEmpty) Empty(h, 'Your answers are kept here', icon: Icons.history),
            for (final e in rows)
              Box(h,
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text('${e['title']}'),
                    subtitle: Text('${e['data']['ask']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                        tooltip: 'Delete',
                        onPressed: () async {
                          if (await drop(context, h, e)) again();
                        },
                        icon: const Icon(Icons.delete_outline)),
                    children: [AnswerBox(h, '${e['data']['text']}')],
                  )),
          ]));
}

// ---- room planner ----

class PlannerTab extends StatelessWidget {
  const PlannerTab(this.h, {super.key});
  final Hub h;

  @override
  Widget build(BuildContext context) => KeptPage(h, addText: 'New room', add: (c, again) async {
        await h.open(c, RoomPage(h, null));
        again();
      }, (context, rows, _, again) => ListView(padding: _pad, children: [
            Text('${h.info['tagline']}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: h.strong)),
            const SizedBox(height: 14),
            if (rows.isEmpty) Empty(h, 'Draw your first room', icon: Icons.design_services_outlined),
            for (final e in rows)
              Box(h,
                  onTap: () async {
                    await h.open(context, RoomPage(h, e));
                    again();
                  },
                  child: Row(children: [
                    SizedBox(
                        width: 84,
                        height: 84,
                        child: Center(
                            child: AspectRatio(
                                aspectRatio: Hub.number(e['data']['w']) / max(1, Hub.number(e['data']['h'])),
                                child: LayoutBuilder(builder: (_, c) => _room(h, Json.from(e['data']), c.maxWidth))))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${e['title']}', style: const TextStyle(fontWeight: FontWeight.w700)), Text('${Hub.plain(Hub.number(e['data']['w']) / 100)} x ${Hub.plain(Hub.number(e['data']['h']) / 100)} m, ${(e['data']['things'] as List? ?? []).length} things', style: TextStyle(color: h.faint))])),
                    IconButton(
                        tooltip: 'Delete',
                        onPressed: () async {
                          if (await drop(context, h, e)) again();
                        },
                        icon: const Icon(Icons.delete_outline)),
                  ])),
          ]));
}

Widget _room(Hub h, Json d, double width) {
  final k = width / max(1, Hub.number(d['w']));
  return Container(
    decoration: BoxDecoration(color: h.card, border: Border.all(color: h.strong, width: 2)),
    child: Stack(children: [
      for (final t in Hub.list(d['things']))
        Positioned(
            left: Hub.number(t['x']) * k,
            top: Hub.number(t['y']) * k,
            child: Container(width: Hub.number(t['w']) * k, height: Hub.number(t['h']) * k, color: h.accent.withOpacity(.6))),
    ]),
  );
}

class RoomPage extends StatefulWidget {
  const RoomPage(this.h, this.e, {super.key});
  final Hub h;
  final Json? e;

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  late final name = TextEditingController(text: '${widget.e?['title'] ?? 'My room'}');
  late double w = widget.e == null ? 400 : Hub.number(widget.e!['data']['w']);
  late double d = widget.e == null ? 350 : Hub.number(widget.e!['data']['h']);
  late final List<Json> things = Hub.list(widget.e?['data']['things']);
  List<Json> shop = [];
  int? sel;
  bool busy = false;

  Hub get h => widget.h;

  @override
  void initState() {
    super.initState();
    loadList(h, 'items').then((r) => mounted ? setState(() => shop = r) : null).catchError((_) => null);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void inside(Json t) {
    t['x'] = Hub.number(t['x']).clamp(0.0, max(0.0, w - Hub.number(t['w'])));
    t['y'] = Hub.number(t['y']).clamp(0.0, max(0.0, d - Hub.number(t['h'])));
  }

  void add(Json i) => setState(() {
        final t = <String, dynamic>{'name': i['title'], 'icon': i['meta']['icon'], 'price': i['price'], 'w': Hub.number(i['meta']['w'] ?? 100), 'h': Hub.number(i['meta']['h'] ?? 100), 'x': w / 3, 'y': d / 3};
        inside(t);
        things.add(t);
        sel = things.length - 1;
      });

  Future<void> save() async {
    if (!await h.ready(context) || !mounted) return;
    setState(() => busy = true);
    final ok = await keep(context, h, {'title': name.text.trim().isEmpty ? 'My room' : name.text.trim(), 'data': {'w': w, 'h': d, 'things': things}}, id: widget.e?['id']);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final sum = things.fold(0.0, (s, t) => s + Hub.number(t['price']));
    return Scaffold(
      appBar: AppBar(title: TextField(controller: name, decoration: const InputDecoration(filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none)), actions: [TextButton(onPressed: busy ? null : save, child: const Text('Save'))]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (final (label, v, set) in [('Width', w, (double x) => w = x), ('Depth', d, (double x) => d = x)])
              Expanded(
                  child: Column(children: [
                Text('$label ${(v / 100).toStringAsFixed(1)} m', style: TextStyle(color: h.faint)),
                Slider(
                    value: v.clamp(150, 1000),
                    min: 150,
                    max: 1000,
                    divisions: 85,
                    onChanged: (x) => setState(() {
                          set(x);
                          things.forEach(inside);
                        })),
              ])),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(builder: (context, c) {
              final k = min(c.maxWidth / w, c.maxHeight / d);
              return Center(
                child: GestureDetector(
                  onTap: () => setState(() => sel = null),
                  child: Container(
                    width: w * k,
                    height: d * k,
                    decoration: BoxDecoration(color: h.card, border: Border.all(color: h.strong, width: 3)),
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (final (n, t) in things.indexed)
                        Positioned(
                          left: Hub.number(t['x']) * k,
                          top: Hub.number(t['y']) * k,
                          child: GestureDetector(
                            onTap: () => setState(() => sel = n),
                            onPanStart: (_) => setState(() => sel = n),
                            onPanUpdate: (u) => setState(() {
                              t['x'] = Hub.number(t['x']) + u.delta.dx / k;
                              t['y'] = Hub.number(t['y']) + u.delta.dy / k;
                              inside(t);
                            }),
                            child: Container(
                              width: Hub.number(t['w']) * k,
                              height: Hub.number(t['h']) * k,
                              decoration: BoxDecoration(color: h.accent.withOpacity(sel == n ? .85 : .5), borderRadius: BorderRadius.circular(4), border: Border.all(color: sel == n ? h.strong : Colors.transparent, width: 2)),
                              child: FittedBox(child: Padding(padding: const EdgeInsets.all(6), child: Icon(iconOf(t['icon']), color: h.text))),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ),
        if (sel != null && sel! < things.length)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(child: Text('${things[sel!]['name']}', style: const TextStyle(fontWeight: FontWeight.w700))),
            IconButton(
                tooltip: 'Turn',
                onPressed: () => setState(() {
                      final t = things[sel!], x = t['w'];
                      t['w'] = t['h'];
                      t['h'] = x;
                      inside(t);
                    }),
                icon: const Icon(Icons.rotate_90_degrees_cw)),
            IconButton(
                tooltip: 'Remove',
                onPressed: () => setState(() {
                      things.removeAt(sel!);
                      sel = null;
                    }),
                icon: const Icon(Icons.delete_outline)),
          ]),
        Text('Furniture ${h.money(sum)}', style: TextStyle(color: h.strong, fontWeight: FontWeight.w800)),
        SafeArea(
          top: false,
          child: SizedBox(
            height: 104,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(12), children: [
              for (final i in shop)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Material(
                    color: h.card,
                    shape: SuperLook.smallShape,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                        onTap: () => add(i),
                        child: SizedBox(width: 92, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(iconOf(i['meta']['icon']), color: h.strong, size: 30), Text('${i['title']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)), Text(h.money(i['price']), style: TextStyle(fontSize: 12, color: h.faint))]))),
                  ),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}
