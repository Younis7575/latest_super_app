import 'package:fuodz/utils/safe.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/orders.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:fuodz/services/http.service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

Future<File?> pickPhoto() async {
  final x = await ImagePicker().pickImage(
      source: ImageSource.gallery, maxWidth: 1800, imageQuality: 85);
  return x == null ? null : File(x.path);
}

Future<File?> pickFile([List<String>? types]) async {
  final r = await FilePicker.platform.pickFiles(
      type: types == null ? FileType.any : FileType.custom,
      allowedExtensions: types);
  final p = r?.files.single.path;
  return p == null ? null : File(p);
}

List<String> choices(dynamic v) => [
      for (final c in '${v ?? ''}'.split(','))
        if (c.trim().isNotEmpty) c.trim()
    ];

// ---- cart ----

class AddToCart extends StatefulWidget {
  const AddToCart(this.h, this.item, {super.key});
  final Hub h;
  final Json item;

  @override
  State<AddToCart> createState() => _AddToCartState();
}

class _AddToCartState extends State<AddToCart> {
  int qty = 1;
  final Map<String, String> picked = {};

  @override
  Widget build(BuildContext context) {
    final h = widget.h, i = widget.item;
    final options = [
      for (final k in (h.config['options'] as List? ?? const []))
        if (choices(i['meta'][k]).isNotEmpty) '$k'
    ];
    final max = i['stock'] == null ? 99 : (i['stock'] as int).clamp(1, 99);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${i['title']}', style: Theme.of(context).textTheme.titleLarge),
      for (final k in options) ...[
        Heading('${k[0].toUpperCase()}${k.substring(1)}', top: 14),
        Wrap(spacing: 8, children: [
          for (final c in choices(i['meta'][k]))
            ChoiceChip(
                label: Text(c),
                selected: picked[k] == c,
                onSelected: (_) => setState(() => picked[k] = c)),
        ]),
      ],
      const SizedBox(height: 14),
      Row(children: [
        const Expanded(child: Text('How many?')),
        Stepper2(qty, (v) => setState(() => qty = v), max: max),
      ]),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: picked.length < options.length
            ? null
            : () {
                final owner = i['owner']?['id'];
                if (h.cart.values.any((l) => l['owner'] != owner)) {
                  Hub.tell(context,
                      'Your cart has things from another seller. Please finish that order first.');
                  return;
                }
                final key = '${i['id']}|$picked';
                final line = h.cart[key];
                h.cart[key] = {
                  'item': i,
                  'owner': owner,
                  'qty': (((line?['qty'] ?? 0) as int) + qty).clamp(1, max),
                  'options': Map.of(picked),
                };
                Navigator.pop(context, true);
              },
        child: Text(picked.length < options.length
            ? 'Please choose first'
            : 'Add  ${h.money(Hub.number(i['price']) * qty)}'),
      ),
    ]);
  }
}

class CartButton extends StatefulWidget {
  const CartButton(this.h, {super.key});
  final Hub h;

  @override
  State<CartButton> createState() => _CartButtonState();
}

class _CartButtonState extends State<CartButton> {
  @override
  Widget build(BuildContext context) {
    final n = widget.h.cart.values.fold<int>(0, (s, l) => s + (l['qty'] as int));
    return IconButton(
      tooltip: 'Cart',
      onPressed: () async {
        await widget.h.open(context, CartPage(widget.h));
        if (mounted) setState(() {});
      },
      icon: Badge(
          isLabelVisible: n > 0,
          label: Text('$n'),
          child: const Icon(Icons.shopping_basket_outlined)),
    );
  }
}

class CartPage extends StatefulWidget {
  const CartPage(this.h, {super.key});
  final Hub h;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final address = TextEditingController();
  final note = TextEditingController();
  DateTime? date;
  String? time;
  String pay = 'wallet';
  File? rx;
  bool busy = false;

  Hub get h => widget.h;
  List<Json> get rows => h.cart.values.toList();
  double get sum =>
      rows.fold(0, (s, l) => s + Hub.number(l['item']['price']) * l['qty']);
  double get least => Hub.number(h.config['min_order']);
  double get fee => h.config['free_from'] != null &&
          sum >= Hub.number(h.config['free_from'])
      ? 0
      : Hub.number(h.config['delivery_fee']);
  bool get needsRx => rows.any((l) => l['item']['meta']['rx'] == 'yes');

  @override
  void dispose() {
    address.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (address.text.trim().isEmpty) {
      return Hub.tell(context, 'Please type your address');
    }
    if (h.config['slots'] == true && (date == null || time == null)) {
      return Hub.tell(context, 'Please choose a delivery time');
    }
    if (needsRx && rx == null) {
      return Hub.tell(context, 'Please add a photo of your prescription');
    }
    if (!await h.ready(context) || !mounted) return;
    setState(() => busy = true);
    final r = await Hub.attempt(
        context,
        () => h.post('orders', {
              'lines': [
                for (final l in rows)
                  {'item_id': l['item']['id'], 'qty': l['qty'], 'options': l['options']}
              ],
              'address': address.text.trim(),
              if (note.text.trim().isNotEmpty) 'note': note.text.trim(),
              if (date != null) 'date': isoDay(date!),
              if (time != null) 'time': time,
              'pay': pay,
            }, {'photo': needsRx ? rx : null}));
    if (!mounted) return;
    setState(() => busy = false);
    if (r != null) {
      h.cart.clear();
      Navigator.pop(context);
      h.open(context, OrderPage(h, Json.from(r['data']), fresh: true));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: rows.isEmpty
            ? Empty(h, 'Your cart is empty')
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final e in h.cart.entries.toList())
                  Box(h,
                      pad: 10,
                      child: Row(children: [
                        Pic(h, e.value['item']['photo'], w: 58, height: 58, radius: 10),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text('${e.value['item']['title']}',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              if ((e.value['options'] as Map).isNotEmpty)
                                Text((e.value['options'] as Map).values.join(', '),
                                    style: TextStyle(color: h.faint)),
                              Text(h.money(Hub.number(e.value['item']['price']) * e.value['qty']),
                                  style: TextStyle(color: h.strong, fontWeight: FontWeight.w700)),
                            ])),
                        Stepper2(e.value['qty'], (v) => setState(() {
                              if (v == 0) {
                                h.cart.remove(e.key);
                              } else {
                                e.value['qty'] = v;
                              }
                            }),
                            min: 0,
                            max: e.value['item']['stock'] ?? 99),
                      ])),
                if (needsRx)
                  Box(h,
                      color: h.accent.withOpacity(.15),
                      onTap: () async {
                        final f = await pickPhoto();
                        if (f != null && mounted) setState(() => rx = f);
                      },
                      child: Row(children: [
                        Icon(rx == null ? Icons.add_a_photo_outlined : Icons.check_circle, color: h.strong),
                        const SizedBox(width: 12),
                        Expanded(child: Text(rx == null ? 'Add a photo of your prescription' : 'Prescription added')),
                      ])),
                const Heading('Delivery'),
                TextField(
                    controller: address,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Address')),
                const SizedBox(height: 12),
                if (h.config['slots'] == true) ...[
                  DayStrip(h, date, (d) => setState(() {
                        date = d;
                        time = null;
                      })),
                  if (date != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Wrap(spacing: 8, runSpacing: 4, children: [
                        for (var x = 9; x <= 20; x++)
                          if (DateTime(date!.year, date!.month, date!.day, x).isAfter(DateTime.now()))
                            ChoiceChip(
                                label: Text('${'$x'.padLeft(2, '0')}:00'),
                                selected: time == '${'$x'.padLeft(2, '0')}:00',
                                onSelected: (_) => setState(() => time = '${'$x'.padLeft(2, '0')}:00')),
                      ]),
                    ),
                ],
                TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)')),
                const Heading('Payment'),
                PayChoice(h, pay, (v) => setState(() => pay = v), cash: true),
                const SizedBox(height: 12),
                Box(h,
                    child: Column(children: [
                      Line(h, 'Items', h.money(sum)),
                      Line(h, 'Delivery', fee == 0 ? 'Free' : h.money(fee)),
                      Line(h, 'Total', h.money(sum + fee), bold: true),
                    ])),
                if (sum < least)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text('The smallest order is ${h.money(least)}. Please add ${h.money(least - sum)} more.', style: TextStyle(color: h.strong, fontWeight: FontWeight.w700))),
                FilledButton(onPressed: busy || sum < least ? null : send, child: Text(busy ? 'Please wait...' : 'Order now')),
              ]),
      );
}

// ---- parts of the order forms ----

class PayChoice extends StatelessWidget {
  const PayChoice(this.h, this.value, this.onChanged, {super.key, required this.cash});
  final Hub h;
  final String value;
  final ValueChanged<String> onChanged;
  final bool cash;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final (id, icon, text) in [
          ('wallet', Icons.account_balance_wallet_outlined, h.user == null ? 'Wallet' : 'Wallet (${h.money(h.balance)})'),
          if (cash) ('cash', Icons.payments_outlined, 'Cash on the spot'),
        ])
          Box(h,
              margin: const EdgeInsets.only(bottom: 8),
              onTap: () => onChanged(id),
              child: Row(children: [
                Icon(icon, color: h.strong),
                const SizedBox(width: 12),
                Expanded(child: Text(text)),
                Icon(value == id ? Icons.radio_button_checked : Icons.radio_button_off, color: h.strong),
              ])),
      ]);
}

/// The next three weeks to choose from.
class DayStrip extends StatelessWidget {
  const DayStrip(this.h, this.value, this.onChanged, {super.key});
  final Hub h;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return SizedBox(
      height: 68,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 21,
        itemBuilder: (_, n) {
          final d = DateTime(now.year, now.month, now.day + n);
          final on = value != null && isoDay(value!) == isoDay(d);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: on ? h.strong : h.card,
              shape: SuperLook.smallShape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(d),
                child: SizedBox(
                  width: 56,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(names[d.weekday - 1], style: TextStyle(fontSize: 12, color: on ? Hub.on(h.strong) : h.faint)),
                    Text('${d.day}', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: on ? Hub.on(h.strong) : h.text)),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Seats in rows of six with an aisle.
class SeatMap extends StatelessWidget {
  const SeatMap(this.h, this.seats, this.chosen, this.onTap, {super.key});
  final Hub h;
  final List<Json> seats;
  final List<String> chosen;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => Column(children: [
        Icon(Icons.flight, color: h.faint),
        for (var r = 0; r < seats.length; r += 6)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var c = r; c < r + 6 && c < seats.length; c++) ...[
              if (c - r == 3) SizedBox(width: 26, child: Text('${r ~/ 6 + 1}', textAlign: TextAlign.center, style: TextStyle(color: h.faint))),
              Padding(
                padding: const EdgeInsets.all(3),
                child: Material(
                  color: seats[c]['taken'] == true
                      ? h.text.withOpacity(.12)
                      : chosen.contains(seats[c]['name'])
                          ? h.accent
                          : h.strong.withOpacity(.16),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10), bottom: Radius.circular(4)),
                  child: InkWell(
                    onTap: seats[c]['taken'] == true ? null : () => onTap(Safe.str(seats[c]['name'])),
                    child: SizedBox(
                        width: 38,
                        height: 38,
                        child: Center(
                            child: seats[c]['taken'] == true
                                ? Icon(Icons.close, size: 15, color: h.faint)
                                : Text('${seats[c]['name']}', style: TextStyle(fontSize: 11.5, color: chosen.contains(seats[c]['name']) ? Hub.on(h.accent) : h.text)))),
                  ),
                ),
              ),
            ],
          ]),
      ]);
}

// ---- one form for each way of ordering ----

class OrderForm extends StatefulWidget {
  const OrderForm(this.h, this.item, {super.key});
  final Hub h;
  final Json item;

  @override
  State<OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<OrderForm> {
  final Map<String, TextEditingController> t = {};
  final List<TextEditingController> people = [TextEditingController()];
  final List<String> seats = [];
  final Set<String> extras = {};
  DateTime? date, end;
  String? time;
  List<Json>? slots;
  int hours = 2, qty = 1, guests = 1;
  String pay = 'wallet';
  File? file;
  bool busy = false;

  Hub get h => widget.h;
  Json get i => widget.item;
  Json get meta => Json.from(i['meta']);
  double get price => Hub.number(i['price']);

  TextEditingController c(String k, [String text = '']) => t[k] ??= TextEditingController(text: text);

  @override
  void initState() {
    super.initState();
    people.first.text = '${h.member?['name'] ?? ''}';
    if (h.kind == 'auction') {
      final next = i['top_bid'] == null ? price : Hub.number(i['top_bid']) + Hub.number(meta['step'] ?? 1);
      c('amount', Hub.plain(next));
    }
    if (h.kind == 'classified') c('amount', Hub.plain(price));
  }

  @override
  void dispose() {
    for (final x in [...t.values, ...people]) {
      x.dispose();
    }
    super.dispose();
  }

  Widget text(String key, String label, {int lines = 1, bool number = false}) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
            controller: c(key),
            maxLines: lines,
            onChanged: (_) => setState(() {}),
            keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
            decoration: InputDecoration(labelText: label)),
      );

  int get days => date == null || end == null ? 0 : DateTime.utc(end!.year, end!.month, end!.day).difference(DateTime.utc(date!.year, date!.month, date!.day)).inDays;

  double get total => switch (h.kind) {
        'stay' => days * (price * qty + extras.fold(0.0, (s, k) => s + Hub.number(meta[k]))),
        'hourly' => price * hours * (meta['kw'] == null ? 1 : Hub.number(meta['kw'])),
        'trip' || 'event' => price * (h.config['seat_map'] == true ? seats.length : people.length),
        'auction' || 'bill' => Hub.number(c('amount').text),
        'classified' || 'property' || 'job' => 0,
        _ => price,
      };

  Future<void> loadSlots() async {
    setState(() {
      slots = null;
      time = null;
    });
    final day = date!;
    final d = await Hub.attempt(context, () => loadList(h, 'items/${i['id']}/slots', {'date': isoDay(day)}));
    if (mounted && date == day) setState(() => slots = d ?? []);
  }

  Future<void> send() async {
    String? bad;
    if (const {'stay'}.contains(h.kind) && days < 1) bad = 'Please choose the first and last day';
    if (const {'slot', 'property', 'hourly'}.contains(h.kind) && (date == null || time == null)) bad = 'Please choose a day and a time';
    if (h.kind == 'trip' && i['starts_at'] == null && date == null) bad = 'Please choose a day';
    if (h.config['seat_map'] == true && seats.isEmpty) bad = 'Please choose a seat';
    if (const {'trip', 'event'}.contains(h.kind) && people.any((p) => p.text.trim().isEmpty)) bad = 'Please type every name';
    if (h.kind == 'hourly' && c('reference').text.trim().isEmpty) bad = 'Please type your ${'${h.config['reference'] ?? 'number'}'.toLowerCase()}';
    if (h.config['address'] == true && c('address').text.trim().isEmpty) bad = 'Please type your address';
    if (bad != null) return Hub.tell(context, bad);
    setState(() => busy = true);
    final body = {
      'item_id': i['id'],
      if (date != null) 'date': isoDay(date!),
      if (end != null) 'end': isoDay(end!),
      if (time != null) 'time': time,
      for (final e in t.entries)
        if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
      if (h.kind == 'stay') ...{'qty': qty, 'guests': guests, 'extras': extras.toList()},
      if (h.kind == 'hourly') 'hours': hours,
      if (const {'trip', 'event'}.contains(h.kind)) 'people': [for (final p in people) p.text.trim()],
      if (seats.isNotEmpty) 'seats': seats,
      if (cash) 'pay': pay,
    };
    final r = await Hub.attempt(context, () async {
      final r = await h.post('orders', body, {'photo': file});
      try {
        await h.load();
      } on HubError catch (_) {}
      return r;
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (r != null) Navigator.pop(context, Json.from(r['data']));
  }

  bool get cash => const {'stay', 'slot'}.contains(h.kind);

  List<Widget> form() {
    switch (h.kind) {
      case 'deal':
        return [
          Text('You get a code to show at the counter. ${meta['terms'] ?? ''}'),
        ];
      case 'auction':
        return [
          Text('The amount is held from your wallet and comes back at once when somebody bids more.', style: TextStyle(color: h.faint)),
          text('amount', 'Your bid', number: true),
        ];
      case 'classified':
        return [
          Text('You meet the seller and pay each other directly.', style: TextStyle(color: h.faint)),
          text('amount', 'Your offer', number: true),
          text('note', 'Message to the seller', lines: 3),
        ];
      case 'stay':
        return [
          OutlinedButton.icon(
              onPressed: () async {
                final now = DateTime.now();
                final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year, now.month, now.day),
                    lastDate: now.add(const Duration(days: 330)));
                if (r != null && mounted) {
                  setState(() {
                    date = r.start;
                    end = r.end;
                  });
                }
              },
              icon: const Icon(Icons.date_range),
              label: Text(days < 1 ? 'Choose dates' : '${day(date!)} - ${day(end!)}  ($days ${h.config['unit'] ?? 'day'}${days == 1 ? '' : 's'})')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Text(h.config['unit'] == 'night' ? 'Rooms' : 'Cars')),
            Stepper2(qty, (v) => setState(() => qty = v), max: ((i['stock'] ?? 9) as int).clamp(1, 20)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Expanded(child: Text('People')),
            Stepper2(guests, (v) => setState(() => guests = v), max: 100),
          ]),
          for (final e in Json.from(h.config['extras'] ?? {}).entries)
            if (meta[e.key] != null)
              CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: extras.contains(e.key),
                  onChanged: (v) => setState(() => v! ? extras.add(e.key) : extras.remove(e.key)),
                  title: Text('${e.value}'),
                  secondary: Text('+${h.money(meta[e.key])}')),
        ];
      case 'hourly':
        final now = DateTime.now();
        return [
          DayStrip(h, date, (d) => setState(() {
                date = d;
                time = null;
              })),
          const SizedBox(height: 10),
          if (date != null)
            SizedBox(
              height: 46,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (var m = 0; m < 48; m++)
                  if (DateTime(date!.year, date!.month, date!.day, m ~/ 2, m.isOdd ? 30 : 0).isAfter(now))
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Builder(builder: (_) {
                        final s = '${'${m ~/ 2}'.padLeft(2, '0')}:${m.isOdd ? '30' : '00'}';
                        return ChoiceChip(label: Text(s), selected: time == s, onSelected: (_) => setState(() => time = s));
                      }),
                    ),
              ]),
            ),
          const SizedBox(height: 10),
          Row(children: [
            const Expanded(child: Text('Hours')),
            Stepper2(hours, (v) => setState(() => hours = v), max: 24),
          ]),
          if (meta['kw'] != null) Text('About ${Hub.plain(hours * Hub.number(meta['kw']))} kWh', style: TextStyle(color: h.faint)),
          text('reference', '${h.config['reference'] ?? 'Number'}'),
        ];
      case 'slot':
      case 'property':
        return [
          DayStrip(h, date, (d) {
            date = d;
            loadSlots();
          }),
          const SizedBox(height: 10),
          if (date != null && slots == null) const Center(child: CircularProgressIndicator()),
          if (slots != null)
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final s in slots!)
                ChoiceChip(
                    label: Text('${s['time']}'),
                    selected: time == s['time'],
                    onSelected: s['left'] == 0 ? null : (_) => setState(() => time = s['time'])),
            ]),
          if (slots != null && slots!.every((s) => s['left'] == 0)) const Text('No free time on this day.'),
          text('name', '${h.config['person'] ?? 'Name'}'),
          if (h.config['address'] == true) text('address', 'Address', lines: 2),
          text('note', 'Note (optional)', lines: 2),
        ];
      case 'trip':
      case 'event':
        final map = h.config['seat_map'] == true;
        return [
          if (i['starts_at'] == null) ...[
            DayStrip(h, date, (d) => setState(() => date = d)),
            const SizedBox(height: 10),
          ],
          if (map)
            SeatMap(h, Hub.list(i['seats']), seats, (s) => setState(() {
                  if (seats.contains(s)) {
                    final n = seats.indexOf(s);
                    seats.removeAt(n);
                    if (people.length > 1) people.removeAt(n).dispose();
                  } else if (seats.length < 9) {
                    seats.add(s);
                    if (seats.length > people.length) people.add(TextEditingController());
                  }
                }))
          else
            Row(children: [
              const Expanded(child: Text('Tickets')),
              Stepper2(people.length, (v) => setState(() {
                    if (v > people.length) {
                      people.add(TextEditingController());
                    } else {
                      people.removeLast().dispose();
                    }
                  }),
                  max: 9),
            ]),
          for (final (n, p) in people.indexed)
            if (!map || n < seats.length)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(controller: p, decoration: InputDecoration(labelText: '${h.config['person'] ?? 'Name'} ${n + 1}${map ? '  (seat ${seats[n]})' : ''}')),
              ),
        ];
      case 'job':
        c('phone', '${h.member?['phone'] ?? ''}');
        return [
          text('note', 'Why are you the right person?', lines: 6),
          text('phone', 'Phone'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: () async {
                final f = await pickFile(['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png']);
                if (f != null && mounted) setState(() => file = f);
              },
              icon: Icon(file == null ? Icons.attach_file : Icons.check),
              label: Text(file == null ? 'Add your CV' : file!.path.split('/').last, overflow: TextOverflow.ellipsis)),
        ];
      case 'bill':
        return [
          text('reference', '${meta['number_label'] ?? 'Number'}${meta['digits'] == null ? '' : ' (${meta['digits']} digits)'}'),
          text('amount', 'Amount', number: true),
        ];
    }
    return [];
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${i['title']}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...form(),
        const SizedBox(height: 16),
        if (cash) PayChoice(h, pay, (v) => setState(() => pay = v), cash: true),
        if (total > 0)
          Line(h, cash ? 'Total' : 'From your wallet (${h.money(h.balance)})', h.money(total), bold: true),
        const SizedBox(height: 8),
        FilledButton(onPressed: busy ? null : send, child: Text(busy ? 'Please wait...' : h.kind == 'classified' || h.kind == 'job' ? 'Send' : 'Confirm')),
      ]);
}

// ---- courier ----

class CourierTab extends StatefulWidget {
  const CourierTab(this.h, {super.key});
  final Hub h;

  @override
  State<CourierTab> createState() => _CourierTabState();
}

class _CourierTabState extends State<CourierTab> {
  Json? from, to;
  double weight = 1;
  List<Json>? offers;
  bool busy = false;

  Hub get h => widget.h;

  Json get way => {
        'weight': weight,
        'from_lat': from!['lat'], 'from_lng': from!['lng'],
        'to_lat': to!['lat'], 'to_lng': to!['lng'],
      };

  Future<void> pick(bool start) async {
    final a = await h.open<Json>(context, AddressSearch(h, start ? 'Pick up from' : 'Deliver to'));
    if (a == null || !mounted) return;
    setState(() {
      start ? from = a : to = a;
      offers = null;
    });
    price();
  }

  Future<void> price() async {
    if (from == null || to == null) return;
    setState(() => busy = true);
    final r = await Hub.attempt(context, () => h.post('quote', way));
    if (mounted) {
      setState(() {
        busy = false;
        offers = r == null ? null : Hub.list(r['data']);
      });
    }
  }

  Future<void> send(Json o) async {
    if (!await h.ready(context) || !mounted) return;
    final e = await h.sheet<Json>(context, _CourierForm(h, o, {...way, 'from': from!['text'], 'to': to!['text']}));
    if (e != null && mounted) h.open(context, OrderPage(h, e, fresh: true));
  }

  Widget place(bool start) {
    final a = start ? from : to;
    return InkWell(
      onTap: () => pick(start),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Icon(start ? Icons.trip_origin : Icons.place, color: start ? h.strong : h.accent),
          const SizedBox(width: 12),
          Expanded(
              child: Text(a == null ? (start ? 'Pick up from' : 'Deliver to') : '${a['text']}',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: a == null ? h.faint : h.text, fontWeight: FontWeight.w600))),
          Icon(Icons.search, color: h.faint),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text('${h.info['tagline']}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Box(h, child: Column(children: [place(true), const Divider(height: 1), place(false)])),
        Box(h,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Expanded(child: Text('Weight')), Text('${Hub.plain(weight)} kg', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))]),
              Slider(value: weight, min: .5, max: 100, divisions: 199, onChanged: (v) => setState(() => weight = v), onChangeEnd: (_) => price()),
            ])),
        if (busy) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
        if (!busy && offers == null)
          Padding(padding: const EdgeInsets.all(12), child: Text('Choose both addresses to see the prices.', textAlign: TextAlign.center, style: TextStyle(color: h.faint))),
        if (!busy && offers != null) ...[
          Heading('${Hub.plain(offers!.isEmpty ? 0 : Hub.number(offers!.first['km']))} km by road'),
          for (final o in offers!)
            Box(h,
                onTap: () => send(o),
                child: Row(children: [
                  Pic(h, o['item']['photo'], w: 54, height: 54, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${o['item']['title']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${o['item']['subtitle']}', style: TextStyle(color: h.faint)),
                    Text('${o['item']['meta']['speed'] ?? ''}', style: TextStyle(color: h.strong)),
                  ])),
                  Text(h.money(o['price']), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ])),
        ],
      ]);
}

class _CourierForm extends StatefulWidget {
  const _CourierForm(this.h, this.offer, this.way);
  final Hub h;
  final Json offer, way;

  @override
  State<_CourierForm> createState() => _CourierFormState();
}

class _CourierFormState extends State<_CourierForm> {
  final t = {for (final k in ['receiver', 'phone', 'contents']) k: TextEditingController()};
  String pay = 'wallet';
  bool busy = false;

  @override
  void dispose() {
    for (final c in t.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${widget.offer['item']['title']}', style: Theme.of(context).textTheme.titleLarge),
        for (final (k, l) in [('receiver', 'Name of the receiver'), ('phone', 'Phone of the receiver'), ('contents', 'What is inside? (optional)')])
          Padding(padding: const EdgeInsets.only(top: 12), child: TextField(controller: t[k], decoration: InputDecoration(labelText: l))),
        const SizedBox(height: 14),
        PayChoice(widget.h, pay, (v) => setState(() => pay = v), cash: true),
        Line(widget.h, 'Total', widget.h.money(widget.offer['price']), bold: true),
        const SizedBox(height: 8),
        FilledButton(
            onPressed: busy
                ? null
                : () async {
                    if (t['receiver']!.text.trim().isEmpty || t['phone']!.text.trim().isEmpty) {
                      return Hub.tell(context, 'Please type the name and phone of the receiver');
                    }
                    setState(() => busy = true);
                    final r = await Hub.attempt(
                        context,
                        () => widget.h.post('orders', {
                              ...widget.way,
                              'item_id': widget.offer['item']['id'],
                              for (final e in t.entries)
                                if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
                              'pay': pay,
                            }));
                    if (!context.mounted) return;
                    setState(() => busy = false);
                    if (r != null) Navigator.pop(context, Json.from(r['data']));
                  },
            child: const Text('Send the parcel')),
      ]);
}

/// Addresses come from our own server, like everywhere else in the app.
class AddressSearch extends StatefulWidget {
  const AddressSearch(this.h, this.title, {super.key});
  final Hub h;
  final String title;

  @override
  State<AddressSearch> createState() => _AddressSearchState();
}

class _AddressSearchState extends State<AddressSearch> {
  final text = TextEditingController();
  List<Json>? found;
  bool busy = false;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> search() async {
    if (text.text.trim().length < 3) return;
    setState(() => busy = true);
    try {
      final r = await HttpService().get(Api.geocoderReserve, queryParameters: {'keyword': text.text.trim()});
      if (r.data is! Map || r.data['data'] is! List) throw 'no answer';
      found = Hub.list(r.data['data']);
    } catch (_) {
      if (mounted) Hub.say(context, 'Could not search. Please check your internet.');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
                controller: text,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => search(),
                decoration: InputDecoration(hintText: 'Street, place or city', suffixIcon: IconButton(tooltip: 'Search', onPressed: search, icon: const Icon(Icons.search)))),
          ),
          if (busy) const LinearProgressIndicator(),
          Expanded(
            child: found == null
                ? Empty(widget.h, 'Type an address and press search', icon: Icons.place_outlined)
                : found!.isEmpty
                    ? Empty(widget.h, 'Nothing found', icon: Icons.search_off)
                    : ListView(children: [
                        for (final a in found!)
                          ListTile(
                              leading: const Icon(Icons.place_outlined),
                              title: Text('${a['name'] ?? a['formatted_address']}'),
                              subtitle: Text('${a['formatted_address'] ?? ''}', maxLines: 2, overflow: TextOverflow.ellipsis),
                              onTap: () => Navigator.pop(context, <String, dynamic>{
                                    'text': a['formatted_address'] ?? a['name'],
                                    'lat': a['geometry']['location']['lat'],
                                    'lng': a['geometry']['location']['lng'],
                                  })),
                      ]),
          ),
        ]),
      );
}
