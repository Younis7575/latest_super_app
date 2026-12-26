import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/hub/catalog.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/order.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

Color statusColor(Hub h, String s) => switch (s) {
      'done' => const Color(0xFF2E9E5B),
      'cancelled' || 'rejected' || 'outbid' => const Color(0xFFD84343),
      'pending' => const Color(0xFFE08A00),
      _ => h.strong,
    };

/// The same step has another name in a hotel, a job or a courier app.
String statusText(Hub h, Json e, {bool sells = false}) {
  final s = '${e['status']}';
  final special = switch ((h.kind, s)) {
    ('auction', 'pending') => 'Highest bid',
    ('auction', 'confirmed') => sells ? 'Sold, please send it' : 'You won',
    ('auction' || 'cart', 'active') => 'On the way',
    ('courier', 'confirmed') => 'Pick-up planned',
    ('courier', 'active') => 'On the way',
    ('courier', 'done') => 'Delivered',
    ('cart', 'done') => 'Received',
    ('classified', 'pending') => 'Offer sent',
    ('classified', 'confirmed') => 'Accepted',
    ('job', 'pending') => 'Sent',
    ('job', 'confirmed') => 'Invited',
    ('job', 'done') => 'Hired',
    ('deal', 'confirmed') => 'Ready to use',
    ('deal', 'done') => 'Used',
    ('trip' || 'event' || 'hourly', 'confirmed') => 'Booked',
    ('bill', 'pending') => 'Being paid',
    ('bill', 'done') => 'Paid',
    ('transfer', 'done') => 'Sent',
    ('course', 'active') => 'Learning',
    _ => null,
  };
  return special ?? '${e['status_label']}';
}

class OrderRow extends StatelessWidget {
  const OrderRow(this.h, this.e, {super.key, this.sells = false, this.back});
  final Hub h;
  final Json e;
  final bool sells;
  final VoidCallback? back;

  @override
  Widget build(BuildContext context) {
    final from = at(e['starts_at']);
    return Box(h,
        onTap: () => h.open(context, OrderPage(h, e, sells: sells)).then((_) => back?.call()),
        child: Row(children: [
          CircleAvatar(backgroundColor: h.strong.withOpacity(.14), child: Icon(kindIcon(h.kind), color: h.strong)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${e['title']}${e['qty'] > 1 ? '  x${e['qty']}' : ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(from == null ? dayTime(at(e['created_at'])!) : dayTime(from), style: TextStyle(fontSize: 12.5, color: h.faint)),
            const SizedBox(height: 5),
            Tag(statusText(h, e, sells: sells), statusColor(h, Safe.str(e['status']))),
          ])),
          if (Hub.number(e['amount']) > 0) Text(h.money(e['amount']), style: const TextStyle(fontWeight: FontWeight.w800)),
        ]));
  }
}

class OrderList extends StatelessWidget {
  const OrderList(this.h, {super.key, this.sells = false});
  final Hub h;
  final bool sells;

  @override
  Widget build(BuildContext context) => Loader<List<Json>>(h,
      load: () => loadList(h, 'orders', {if (sells) 'sales': 1}),
      builder: (context, rows, again) => ListView(padding: const EdgeInsets.all(16), children: [
            if (rows.isEmpty) Padding(padding: const EdgeInsets.only(top: 80), child: Empty(h, sells ? 'Nobody has ordered yet' : 'Nothing here yet')),
            for (final e in rows) OrderRow(h, e, sells: sells, back: again),
          ]));
}

/// Fetches a private file with the user's token and opens it.
Future<void> openFile(BuildContext context, Hub h, Json e) async {
  Hub.say(context, 'Opening...');
  await Hub.attempt(context, () async {
    final http.Response r;
    try {
      r = await http.get(h.uri('files/${e['id']}'), headers: await Hub.headers());
    } catch (_) {
      throw HubError('No connection');
    }
    if (r.statusCode != 200) throw HubError('The file could not be opened');
    final name = RegExp(r'filename="?([^";]+)').firstMatch(r.headers['content-disposition'] ?? '')?.group(1) ?? 'file';
    final f = File('${(await getTemporaryDirectory()).path}/${e['id']}_${name.replaceAll('/', '_')}');
    await f.writeAsBytes(r.bodyBytes);
    final o = await OpenFilex.open(f.path);
    if (o.type != ResultType.done) throw HubError('No app on this phone can open the file');
  });
}

class OrderPage extends StatefulWidget {
  const OrderPage(this.h, this.e, {super.key, this.sells = false, this.fresh = false});
  final Hub h;
  final Json e;
  final bool sells, fresh;

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late Json e = widget.e;
  bool busy = false;

  Hub get h => widget.h;

  Future<void> move(String to, {String? ask, String? code}) async {
    if (ask != null && !await Hub.ask(context, ask)) return;
    if (!mounted) return;
    setState(() => busy = true);
    final r = await Hub.attempt(context, () => h.post('orders/${e['id']}', {'status': to, if (code != null) 'code': code}));
    if (mounted) {
      setState(() {
        busy = false;
        if (r != null) e = Json.from(r['data']);
      });
    }
  }

  Future<void> redeem() async {
    final c = TextEditingController();
    final code = await showDialog<String>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('Code on the voucher'),
              content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.characters),
              actions: [FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('Use it'))],
            ));
    if ((code ?? '').isNotEmpty) move('done', code: code);
  }

  List<Widget> buttons() {
    final s = e['status'];
    Widget b(String text, VoidCallback f, {bool main = true}) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: SizedBox(width: double.infinity, child: main ? FilledButton(onPressed: busy ? null : f, child: Text(text)) : OutlinedButton(onPressed: busy ? null : f, child: Text(text))));
    if (widget.sells) {
      if (!const ['pending', 'confirmed', 'active'].contains(s) || h.kind == 'course' || (h.kind == 'auction' && s == 'pending')) return [];
      final goods = h.kind == 'cart' || h.kind == 'auction';
      return [
        if (s == 'pending') b(h.kind == 'job' ? 'Invite' : 'Accept', () => move('confirmed')),
        if (s == 'confirmed' && goods) b('It is on the way', () => move('active')),
        if (s == 'confirmed' && h.kind == 'deal') b('Use the voucher', redeem),
        if (s != 'pending' && !goods && h.kind != 'deal' && h.kind != 'classified') b(h.kind == 'job' ? 'Hired' : 'Finished', () => move('done')),
        if (s != 'pending' && goods && e['paid'] != true) b('Finished', () => move('done')),
        if (h.kind != 'classified' || s == 'pending') b('Reject', () => move('rejected', ask: 'Reject this? Money that was paid goes back.'), main: false),
      ];
    }
    final start = at(e['starts_at']);
    return [
      if (const ['confirmed', 'active'].contains(s) && (h.kind == 'cart' || h.kind == 'auction')) b('I have received it', () => move('received', ask: 'Have you got everything? The seller is paid now.')),
      if (const ['pending', 'confirmed'].contains(s) && !const ['auction', 'course', 'transfer'].contains(h.kind) && (start == null || start.isAfter(DateTime.now())))
        b('Cancel', () => move('cancelled', ask: 'Cancel this? What you paid from the wallet comes back.'), main: false),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final d = Json.from(e['data']);
    final from = at(e['starts_at']), to = at(e['ends_at']);
    final ticket = !widget.sells && const {'deal', 'trip', 'event', 'hourly', 'stay'}.contains(h.kind) && !const ['cancelled', 'rejected'].contains(e['status']);
    return Scaffold(
      appBar: AppBar(title: Text(h.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (widget.fresh && !const ['cancelled', 'rejected'].contains(e['status']))
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(children: [
              Icon(Icons.check_circle, size: 62, color: h.strong),
              const SizedBox(height: 6),
              Text('All set!', style: Theme.of(context).textTheme.headlineSmall),
            ]),
          ),
        if (ticket)
          Box(h,
              child: Column(children: [
                Container(color: Colors.white, padding: const EdgeInsets.all(8), child: QrImageView(data: '${e['code']}', size: 150)),
                const SizedBox(height: 8),
                InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: '${e['code']}'));
                      Hub.say(context, 'Code copied');
                    },
                    child: Text('${e['code']}', style: const TextStyle(fontSize: 22, letterSpacing: 3, fontWeight: FontWeight.w800))),
              ])),
        Box(h,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('${e['title']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                Tag(statusText(h, e, sells: widget.sells), statusColor(h, Safe.str(e['status']))),
              ]),
              const SizedBox(height: 10),
              for (final l in Hub.list(d['lines'])) Line(h, '${l['qty']} x ${l['title']}${l['options'] is Map && (l['options'] as Map).isNotEmpty ? ' (${(l['options'] as Map).values.join(', ')})' : ''}', h.money(Hub.number(l['price']) * l['qty'])),
              if (d['fee'] != null) Line(h, 'Delivery', h.money(d['fee'])),
              if (from != null) Line(h, 'From', h.kind == 'stay' ? day(from) : dayTime(from)),
              if (to != null) Line(h, h.kind == 'deal' ? 'Valid until' : 'Until', h.kind == 'stay' ? day(to) : dayTime(to)),
              for (final (k, l) in const [('from', 'From'), ('to', 'To'), ('receiver', 'Receiver'), ('phone', 'Phone'), ('weight', 'Weight (kg)'), ('km', 'Distance (km)'), ('contents', 'Inside'), ('guests', 'People'), ('hours', 'Hours'), ('kwh', 'Energy (kWh)'), ('reference', 'Number'), ('name', 'Name'), ('address', 'Address'), ('terms', 'Terms'), ('note', 'Note')])
                if (d[k] != null && '${d[k]}'.isNotEmpty) Line(h, l, '${d[k]}'),
              for (final (k, l) in const [('people', 'Names'), ('seats', 'Seats'), ('extras', 'Extras')])
                if (d[k] is List && (d[k] as List).isNotEmpty) Line(h, l, (d[k] as List).join(', ')),
              if (e['person'] != null) Line(h, widget.sells ? 'Customer' : 'With', [e['person']['name'], e['person']['phone']].where((x) => x != null && '$x'.isNotEmpty).join('\n')),
              if (e['code'] != '' && !ticket) Line(h, 'Number of this order', '${e['code']}'),
              if (Hub.number(e['amount']) > 0) Line(h, e['paid'] == true ? (e['settled'] == 'refunded' ? 'Paid back' : 'Paid from the wallet') : h.kind == 'classified' ? 'Offer' : 'To pay in cash', h.money(e['amount']), bold: true),
            ])),
        if (e['has_file'] == true) OutlinedButton.icon(onPressed: () => openFile(context, h, e), icon: const Icon(Icons.attach_file), label: const Text('Open the attached file')),
        if ((d['steps'] as List? ?? []).isNotEmpty) ...[
          const Heading('What happened'),
          for (final s in Hub.list(d['steps']))
            ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(Icons.circle, size: 12, color: statusColor(h, Safe.str(s['status']))),
                title: Text(statusText(h, {...e, 'status': s['status'], 'status_label': '${s['status']}'.replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase())}, sells: widget.sells)),
                trailing: Text('${s['at']}', style: TextStyle(color: h.faint))),
        ],
        ...buttons(),
      ]),
    );
  }
}

// ---- account ----

class AccountTab extends StatelessWidget {
  const AccountTab(this.h, {super.key});
  final Hub h;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: h,
      builder: (context, _) {
        final m = h.member;
        if (m == null) {
          return Empty(h, h.user == null ? 'Login and register to use everything here.' : 'You are not registered in this app yet.',
              icon: Icons.person_add_alt, action: h.user == null ? 'Login' : 'Register', onAction: () => h.ready(context));
        }
        final anyone = h.canAdd && h.info['can_partner'] != true;
        Widget go(IconData icon, String text, VoidCallback f, {String? sub}) => Box(h,
            onTap: f,
            margin: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Icon(icon, color: h.strong),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(text), if (sub != null) Text(sub, style: TextStyle(fontSize: 12.5, color: h.faint))])),
              Icon(Icons.chevron_right, color: h.faint),
            ]));
        Widget page(String title, Widget body) => Scaffold(appBar: AppBar(title: Text(title)), body: body);
        return ListView(padding: const EdgeInsets.all(16), children: [
          Box(h,
              color: h.color,
              pad: 20,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: h.text),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${m['name']}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                  Text([m['phone'], m['city']].where((x) => x != null && '$x'.isNotEmpty).join('  ')),
                  if (m['partner'] != null) Text('${m['business'] ?? ''}  (${m['partner'] == 'approved' ? 'seller' : 'seller, ${m['partner']}'})'),
                  const SizedBox(height: 8),
                  Text('Wallet ${h.money(h.balance)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
              )),
          go(Icons.edit_outlined, 'Change my details', () => h.sheet(context, JoinForm(h))),
          if (h.info['can_partner'] == true && m['partner'] == null) go(Icons.storefront_outlined, 'Offer something yourself', () => h.sheet(context, JoinForm(h, seller: true)), sub: 'Register as a seller in ${h.name}'),
          if (m['partner'] == 'pending') Padding(padding: const EdgeInsets.all(12), child: Text('We are checking your registration as a seller.', style: TextStyle(color: h.faint))),
          if (h.canAdd) ...[
            Heading(anyone ? 'What I offer' : 'My business'),
            go(Icons.inventory_2_outlined, 'My entries', () => h.open(context, MyItems(h)), sub: 'Add, change or remove'),
            go(Icons.move_to_inbox_outlined, h.kind == 'job' ? 'Applications' : h.kind == 'classified' ? 'Offers I got' : 'Orders I got', () => h.open(context, page('From customers', OrderList(h, sells: true)))),
          ],
        ]);
      });
}

class MyItems extends StatefulWidget {
  const MyItems(this.h, {super.key});
  final Hub h;

  @override
  State<MyItems> createState() => _MyItemsState();
}

class _MyItemsState extends State<MyItems> {
  final loader = GlobalKey<LoaderState<List<Json>>>();
  Hub get h => widget.h;

  Future<void> edit([Json? i]) async {
    if (await h.open<bool>(context, ItemEditor(h, i)) == true) loader.currentState?.again();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My entries')),
        floatingActionButton: FloatingActionButton.extended(onPressed: edit, icon: const Icon(Icons.add), label: const Text('Add')),
        body: Loader<List<Json>>(h,
            key: loader,
            load: () => loadList(h, 'items', {'mine': 1}),
            builder: (context, rows, again) => ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
                  if (rows.isEmpty) Padding(padding: const EdgeInsets.only(top: 80), child: Empty(h, 'Add your first entry. Everybody sees it at once.')),
                  for (final i in rows)
                    Box(h,
                        onTap: () => edit(i),
                        pad: 10,
                        child: Row(children: [
                          Pic(h, i['photo'], w: 62, height: 62, radius: 10),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${i['title']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(priceText(h, i), style: TextStyle(color: h.strong)),
                            if (i['is_active'] != true) const Tag('Being checked', Color(0xFFE08A00)),
                            if (i['status'] != 'open') Tag(i['status'] == 'sold' ? 'Sold' : 'Ended', h.strong),
                          ])),
                          IconButton(
                              tooltip: 'Delete',
                              onPressed: () async {
                                if (!await Hub.ask(context, 'Delete "${i['title']}"?') || !context.mounted) return;
                                if (await Hub.attempt(context, () => h.delete('items/${i['id']}')) != null) again();
                              },
                              icon: const Icon(Icons.delete_outline)),
                        ])),
                ])),
      );
}

/// Adding an entry. The fields come from the server, so every app asks for its own things.
class ItemEditor extends StatefulWidget {
  const ItemEditor(this.h, this.item, {super.key});
  final Hub h;
  final Json? item;

  @override
  State<ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<ItemEditor> {
  final form = GlobalKey<FormState>();
  final Map<String, TextEditingController> t = {};
  int? group;
  DateTime? start, end;
  File? photo;
  bool busy = false;

  Hub get h => widget.h;

  TextEditingController c(String k) => t[k] ??= TextEditingController(text: widget.item == null ? '' : () {
        final Json from = Json.from((k.startsWith('meta.') ? widget.item!['meta'] : widget.item!) as Map);
        final v = from[k.replaceFirst('meta.', '')];
        return v == null ? '' : (v is num ? Hub.plain(v) : '$v');
      }());

  @override
  void initState() {
    super.initState();
    group = widget.item?['group_id'];
    start = at(widget.item?['starts_at']);
    end = at(widget.item?['ends_at']);
  }

  @override
  void dispose() {
    for (final x in t.values) {
      x.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> when(DateTime? old) async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: old != null && old.isAfter(now) ? old : now.add(const Duration(days: 1)), firstDate: now, lastDate: now.add(const Duration(days: 365)));
    if (d == null || !mounted) return null;
    final x = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(old ?? DateTime(2020, 1, 1, 18)));
    return x == null ? null : DateTime(d.year, d.month, d.day, x.hour, x.minute);
  }

  Widget field(String key, String label, {bool must = false, bool number = false, int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c(key),
          maxLines: lines,
          keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
          decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
          validator: (v) {
            final s = (v ?? '').trim();
            if (must && s.isEmpty) return 'Please fill this in';
            if (number && s.isNotEmpty && (double.tryParse(s) ?? -1) < 0) return 'Please type a number';
            return null;
          },
        ),
      );

  Future<void> send() async {
    if (!form.currentState!.validate()) return;
    if (h.kind == 'event' && start == null || h.kind == 'auction' && end == null) {
      return Hub.tell(context, 'Please choose the ${h.kind == 'event' ? 'start' : 'end'}');
    }
    setState(() => busy = true);
    String? v(String k) => (t[k]?.text.trim() ?? '').isEmpty ? null : t[k]!.text.trim();
    final body = <String, dynamic>{
      for (final k in ['title', 'subtitle', 'description', 'unit', 'stock', 'address']) k: v(k),
      'price': v('price') ?? '0',
      'group_id': group,
      // The place on the map stays as it was.
      'lat': widget.item?['lat'],
      'lng': widget.item?['lng'],
      if (start != null) 'starts_at': start!.toIso8601String().substring(0, 19),
      if (end != null) 'ends_at': end!.toIso8601String().substring(0, 19),
      'meta': {for (final f in h.fields) '${f['key']}': v('meta.${f['key']}')},
    };
    final r = await Hub.attempt(context, () => h.post(widget.item == null ? 'items' : 'items/${widget.item!['id']}', body, {'photo': photo}));
    if (!mounted) return;
    setState(() => busy = false);
    if (r != null) {
      Navigator.pop(context, true);
      Hub.say(context, r['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = h.kind;
    Widget date(String label, DateTime? v, ValueChanged<DateTime> set) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton.icon(
            onPressed: () async {
              final d = await when(v);
              if (d != null && mounted) setState(() => set(d));
            },
            icon: const Icon(Icons.event),
            label: Text(v == null ? label : '$label: ${dayTime(v)}')));
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? 'New entry' : 'Change entry')),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          GestureDetector(
            onTap: () async {
              final f = await pickPhoto();
              if (f != null && mounted) setState(() => photo = f);
            },
            child: ClipPath(clipper: const CutCardClipper(cut: 16), child: photo != null ? Image.file(photo!, height: 170, width: double.infinity, fit: BoxFit.cover) : Pic(h, widget.item?['photo'], w: double.infinity, height: 170, icon: Icons.add_a_photo_outlined)),
          ),
          const SizedBox(height: 14),
          field('title', k == 'job' ? 'Job title' : 'Title', must: true),
          field('subtitle', 'Short line below the title'),
          if (h.groups.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<int>(
                  value: h.groups.any((g) => g['id'] == group) ? group : null,
                  dropdownColor: h.card,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [for (final g in h.groups) DropdownMenuItem(value: g['id'] as int, child: Text('${g['name']}'))],
                  onChanged: (v) => group = v),
            ),
          if (k != 'job') field('price', k == 'auction' ? 'First bid' : 'Price (0 = free)', must: true, number: true),
          if (const {'cart', 'property'}.contains(k)) field('unit', k == 'cart' ? 'Sold by (kg, piece)' : 'Per (month, or empty for a sale)'),
          if (const {'cart', 'deal', 'stay', 'hourly', 'slot', 'trip', 'event'}.contains(k)) field('stock', 'How many are there? (empty = no limit)', number: true),
          if (const {'classified', 'stay', 'hourly', 'property', 'event'}.contains(k)) field('address', 'Area or address'),
          if (k == 'event') date('Starts', start, (d) => start = d),
          if (k == 'event' || k == 'auction') date(k == 'auction' ? 'Auction ends' : 'Ends', end, (d) => end = d),
          for (final f in h.fields) field('meta.${f['key']}', '${f['label']}', number: f['type'] == 'number', lines: f['type'] == 'lines' ? 6 : 1),
          field('description', 'Description', lines: 5),
          FilledButton(onPressed: busy ? null : send, child: Text(busy ? 'Please wait...' : 'Save')),
        ]),
      ),
    );
  }
}
