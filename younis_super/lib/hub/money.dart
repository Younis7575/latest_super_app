import 'package:flutter/material.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/orders.dart';
import 'package:fuodz/hub/personal.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';

Future<double?> askAmount(BuildContext context, String title, String yes) async {
  final c = TextEditingController();
  final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
            title: Text(title),
            content: TextField(controller: c, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(yes)),
            ],
          ));
  final n = double.tryParse((v ?? '').trim());
  return n == null || n <= 0 ? null : n;
}

/// Balance, savings goals and everything that came in and went out.
class WalletTab extends StatelessWidget {
  const WalletTab(this.h, {super.key});
  final Hub h;

  Future<void> goal(BuildContext context, Future<void> Function() again) async {
    final name = TextEditingController(), target = TextEditingController();
    final ok = await h.sheet<bool>(
        context,
        Builder(
            builder: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('New goal', style: Theme.of(c).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(controller: name, decoration: const InputDecoration(labelText: 'What are you saving for?')),
                  const SizedBox(height: 12),
                  TextField(controller: target, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'How much do you need?')),
                  const SizedBox(height: 14),
                  FilledButton(
                      onPressed: () async {
                        final n = double.tryParse(target.text.trim()) ?? 0;
                        if (name.text.trim().isEmpty || n <= 0) return Hub.tell(c, 'Please type a name and an amount');
                        if (await keep(c, h, {'title': name.text.trim(), 'data': {'target': n}}) && c.mounted) Navigator.pop(c, true);
                      },
                      child: const Text('Save')),
                ])));
    if (ok == true) again();
  }

  @override
  Widget build(BuildContext context) => KeptPage(h, addText: 'New goal', add: goal, (context, rows, _, again) {
        Future<void> move(Json e, bool out) async {
          final n = await askAmount(context, out ? 'Take out of "${e['title']}"' : 'Put into "${e['title']}"', out ? 'Take out' : 'Put in');
          if (n == null || !context.mounted) return;
          if (await Hub.attempt(context, () => h.post('kept/${e['id']}/money', {'amount': n, 'out': out})) != null) {
            await h.load();
            again();
          }
        }

        final saved = rows.fold(0.0, (s, e) => s + Hub.number(e['amount']));
        return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 90), children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [h.color, Color.lerp(h.color, h.accent, .55)!])),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Free to spend', style: TextStyle(color: Colors.white70)),
              Text(h.money(h.balance), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900)),
              const SizedBox(height: 18),
              Text('${h.money(saved)} in goals', style: const TextStyle(color: Colors.white)),
            ]),
          ),
          const Heading('My goals'),
          if (rows.isEmpty) Text('${h.info['tagline']}', style: TextStyle(color: h.faint)),
          for (final e in rows)
            Box(h,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${e['title']}', style: const TextStyle(fontWeight: FontWeight.w700))),
                    Text('${h.money(e['amount'])} of ${h.money(e['data']['target'])}'),
                  ]),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: (Hub.number(e['amount']) / (Hub.number(e['data']['target']) == 0 ? 1 : Hub.number(e['data']['target']))).clamp(0, 1), minHeight: 9, color: h.accent, borderRadius: BorderRadius.circular(8)),
                  Row(children: [
                    TextButton(onPressed: () => move(e, false), child: const Text('Put in')),
                    TextButton(onPressed: Hub.number(e['amount']) > 0 ? () => move(e, true) : null, child: const Text('Take out')),
                    const Spacer(),
                    IconButton(
                        tooltip: 'Delete',
                        onPressed: () async {
                          if (await drop(context, h, e)) {
                            await h.load();
                            again();
                          }
                        },
                        icon: const Icon(Icons.delete_outline)),
                  ]),
                ])),
        ]);
      });
}

class MoneyList extends StatelessWidget {
  const MoneyList(this.h, {super.key});
  final Hub h;

  @override
  Widget build(BuildContext context) => Loader<List<Json>>(h,
      load: () => loadList(h, 'money'),
      builder: (context, rows, _) => ListView(padding: const EdgeInsets.all(16), children: [
            if (rows.isEmpty) Padding(padding: const EdgeInsets.only(top: 80), child: Empty(h, 'No payments yet', icon: Icons.receipt_long_outlined)),
            for (final t in rows)
              Box(h,
                  child: Row(children: [
                    Icon(t['credit'] == true ? Icons.south_west : Icons.north_east, color: t['credit'] == true ? const Color(0xFF2EAE62) : const Color(0xFFE05B5B)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${t['reason']}'), Text('${t['at']}', style: TextStyle(fontSize: 12, color: h.faint))])),
                    Text('${t['credit'] == true ? '+' : '-'}${h.money(t['amount'])}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ])),
          ]));
}

/// Sending money: find the person first, then the amount and the password.
class TransferTab extends StatefulWidget {
  const TransferTab(this.h, {super.key});
  final Hub h;

  @override
  State<TransferTab> createState() => _TransferTabState();
}

class _TransferTabState extends State<TransferTab> {
  final key1 = TextEditingController(), amount = TextEditingController(), note = TextEditingController(), pass = TextEditingController();
  Json? person;
  bool busy = false;

  Hub get h => widget.h;

  @override
  void dispose() {
    for (final c in [key1, amount, note, pass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> find() async {
    if (key1.text.trim().isEmpty || !await h.ready(context) || !mounted) return;
    setState(() => busy = true);
    final r = await Hub.attempt(context, () => h.get('find', {'key': key1.text.trim()}));
    if (mounted) {
      setState(() {
        busy = false;
        person = r == null ? null : Json.from(r['data']);
      });
    }
  }

  Future<void> send() async {
    final n = double.tryParse(amount.text.trim()) ?? 0;
    if (n <= 0 || pass.text.isEmpty) return Hub.tell(context, 'Please type the amount and your password');
    if (!await Hub.ask(context, 'Send ${h.money(n)} to ${person!['name']}? This cannot be taken back.', yes: 'Send') || !mounted) return;
    setState(() => busy = true);
    final r = await Hub.attempt(context, () => h.post('orders', {'to': key1.text.trim(), 'amount': n, 'password': pass.text, if (note.text.trim().isNotEmpty) 'note': note.text.trim()}));
    if (!mounted) return;
    setState(() => busy = false);
    if (r == null) return;
    for (final c in [key1, amount, note, pass]) {
      c.clear();
    }
    setState(() => person = null);
    await Hub.attempt(context, h.load);
    if (mounted) h.open(context, OrderPage(h, Json.from(r['data']), fresh: true));
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(h.member == null ? '${h.info['tagline']}' : h.money(h.balance), textAlign: TextAlign.center, style: TextStyle(fontSize: h.member == null ? 24 : 40, fontWeight: FontWeight.w900, color: h.strong)),
        if (h.member != null) Text('in your wallet', textAlign: TextAlign.center, style: TextStyle(color: h.faint)),
        const SizedBox(height: 22),
        TextField(
            controller: key1,
            onChanged: (_) => person == null ? null : setState(() => person = null),
            onSubmitted: (_) => find(),
            decoration: InputDecoration(labelText: 'Email, phone or code of the person', suffixIcon: IconButton(tooltip: 'Find', onPressed: find, icon: const Icon(Icons.search)))),
        const SizedBox(height: 14),
        if (person == null)
          FilledButton(onPressed: busy ? null : find, child: const Text('Find'))
        else ...[
          Box(h,
              child: Row(children: [
                CircleAvatar(backgroundColor: h.strong, child: Text('${person!['name']}'.characters.first, style: TextStyle(color: Hub.on(h.strong)))),
                const SizedBox(width: 12),
                Expanded(child: Text('${person!['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                Icon(Icons.check_circle, color: h.strong),
              ])),
          TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800), decoration: const InputDecoration(labelText: 'Amount')),
          const SizedBox(height: 12),
          TextField(controller: note, maxLength: 120, decoration: const InputDecoration(labelText: 'Note (optional)')),
          TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Your password')),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: busy ? null : send, icon: const Icon(Icons.send), label: Text(busy ? 'Please wait...' : 'Send')),
        ],
        if (h.user != null && '${h.user!['phone']}'.isNotEmpty) ...[
          const Heading('Get money'),
          Box(h, child: Column(children: [Container(color: Colors.white, padding: const EdgeInsets.all(8), child: QrImageView(data: '${h.user!['phone']}', size: 140)), const SizedBox(height: 6), Text('${h.user!['phone']}')])),
        ],
      ]);
}
