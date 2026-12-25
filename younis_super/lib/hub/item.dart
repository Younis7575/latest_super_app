import 'package:flutter/material.dart';
import 'package:fuodz/hub/catalog.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/order.dart';
import 'package:fuodz/hub/orders.dart';
import 'package:fuodz/hub/play.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// One entry with everything about it, and the button that starts the order.
class ItemPage extends StatefulWidget {
  const ItemPage(this.h, this.id, {super.key});
  final Hub h;
  final int id;

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  final loader = GlobalKey<LoaderState<Json>>();
  bool? saved;

  Hub get h => widget.h;

  Future<void> save() async {
    if (!await h.ready(context) || !mounted) return;
    final r = await Hub.attempt(context, () => h.post('items/${widget.id}/save'));
    if (r != null && mounted) setState(() => saved = r['saved']);
  }

  /// Text of the main button; null when nothing can be done.
  String? action(Json i) {
    final mine = i['my_entry'];
    if (i['owner'] != null && i['owner']['id'] == h.user?['id']) return null;
    if (h.kind == 'course' && mine != null) return 'Continue learning';
    if (i['status'] != 'open' || i['stock'] == 0 || i['left'] == 0) return null;
    if (h.kind == 'deal' && mine != null && !const ['cancelled', 'rejected'].contains(mine['status'])) {
      return 'Show my voucher';
    }
    if (h.kind == 'job' && mine != null && !const ['cancelled', 'rejected'].contains(mine['status'])) {
      return 'See my application';
    }
    return switch (h.kind) {
      'cart' => 'Add to cart',
      'deal' => 'Get this voucher',
      'auction' => 'Place a bid',
      'classified' => 'Make an offer',
      'stay' => 'Choose dates',
      'hourly' => 'Reserve',
      'slot' => 'Choose a time',
      'property' => 'Book a visit',
      'trip' => h.config['seat_map'] == true ? 'Choose seats' : 'Book',
      'event' => 'Get tickets',
      'job' => 'Apply now',
      'course' => Hub.number(i['price']) == 0 ? 'Start for free' : 'Buy this course',
      'bill' => 'Pay a bill',
      _ => null,
    };
  }

  Future<void> act(Json i) async {
    if (!await h.ready(context) || !mounted) return;
    final mine = i['my_entry'] == null ? null : Json.from(i['my_entry']);
    if (mine != null && h.kind == 'course') {
      await h.open(context, CoursePage(h, i, mine));
    } else if (mine != null &&
        (h.kind == 'deal' || h.kind == 'job') &&
        !const ['cancelled', 'rejected'].contains(mine['status'])) {
      await h.open(context, OrderPage(h, mine));
    } else if (h.kind == 'cart') {
      final added = await h.sheet<bool>(context, AddToCart(h, i));
      if (added == true && mounted) {
        Hub.say(context, 'Added to your cart');
        setState(() {});
      }
    } else {
      final e = await h.sheet<Json>(context, OrderForm(h, i));
      if (e != null && mounted) {
        if (h.kind == 'auction') {
          Hub.say(context, 'You have the highest bid');
        } else if (h.kind == 'course') {
          await h.open(context, CoursePage(h, i, e));
        } else {
          await h.open(context, OrderPage(h, e, fresh: true));
        }
      }
    }
    loader.currentState?.again();
  }

  Widget facts(Json i) {
    final meta = Json.from(i['meta']);
    final hide = {'lessons', 'steps', 'prompt', 'cards', 'number_label', 'digits', 'open', 'close', 'step', if (h.kind == 'cart') ...['sizes', 'colours']};
    final from = at(i['starts_at']), to = at(i['ends_at']);
    return Column(children: [
      if ('${i['group']}'.isNotEmpty) Line(h, 'Category', '${i['group']}'),
      if (from != null) Line(h, h.kind == 'trip' ? 'Departure' : 'Starts', dayTime(from)),
      if (to != null && h.kind != 'auction')
        Line(h, h.kind == 'trip' ? 'Arrival' : h.kind == 'job' ? 'Apply until' : 'Ends', dayTime(to)),
      for (final f in h.fields)
        if (!hide.contains(f['key']) && meta[f['key']] != null)
          Line(h, '${f['label']}'.split(' (').first, '${meta[f['key']]}'),
      if (i['left'] != null) Line(h, 'Places left', '${i['left']}'),
      if (h.kind == 'cart' && i['stock'] != null) Line(h, 'In stock', '${i['stock']}'),
      if ('${i['address']}'.isNotEmpty) Line(h, 'Address', '${i['address']}'),
      Line(h, 'Offered by', i['owner'] == null ? h.name : '${i['owner']['name']}'),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(h.name), actions: [
          if (h.kind == 'cart') CartButton(h),
          IconButton(
              tooltip: 'Save',
              onPressed: save,
              icon: Icon(saved == true ? Icons.favorite : Icons.favorite_border,
                  color: saved == true ? h.strong : null)),
        ]),
        body: Loader<Json>(h, key: loader, load: () async {
          final i = await h.get('items/${widget.id}');
          saved = i['saved'];
          Future.microtask(() => mounted ? setState(() {}) : null);
          return i;
        }, builder: (context, i, again) {
          final button = action(i);
          final mine = i['my_entry'];
          return Column(children: [
            Expanded(
              child: ListView(padding: EdgeInsets.zero, children: [
                Pic(h, i['photo'], w: double.infinity, height: 240),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i['title']}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        if ('${i['subtitle']}'.isNotEmpty)
                          Text('${i['subtitle']}',
                              style: TextStyle(color: h.faint, fontSize: 15)),
                        const SizedBox(height: 8),
                        Row(children: [
                          Text(priceText(h, i),
                              style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  color: h.strong)),
                          if (i['old_price'] != null)
                            Text('  ${h.money(i['old_price'])}',
                                style: TextStyle(
                                    color: h.faint,
                                    decoration: TextDecoration.lineThrough)),
                          const Spacer(),
                          Stars(Hub.number(i['stars']), i['reviews'],
                              color: h.faint),
                        ]),
                        if (h.kind == 'auction') _auction(i, again),
                        if (i['status'] != 'open')
                          Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Tag(i['status'] == 'sold' ? 'Sold' : 'Closed',
                                  h.accent, solid: true)),
                        const SizedBox(height: 14),
                        if ('${i['description']}'.isNotEmpty)
                          Text('${i['description']}',
                              style: const TextStyle(height: 1.5)),
                        const SizedBox(height: 14),
                        Box(h, child: facts(i)),
                        if (h.kind == 'course') ...[
                          const Heading('Lessons'),
                          for (final (n, l) in lines(i['meta']['lessons']).indexed)
                            Box(h,
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Row(children: [
                                  CircleAvatar(
                                      radius: 15,
                                      backgroundColor: h.strong.withOpacity(.15),
                                      child: Text('${n + 1}',
                                          style: TextStyle(
                                              fontSize: 13, color: h.strong))),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(l.split('|').first.trim())),
                                  if (l.split('|').length > 1)
                                    Text('${l.split('|')[1].trim()} min',
                                        style: TextStyle(color: h.faint)),
                                ])),
                        ],
                        if (i['lat'] != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: SizedBox(
                              height: 180,
                              child: GoogleMap(
                                initialCameraPosition: CameraPosition(
                                    target: LatLng(Hub.number(i['lat']),
                                        Hub.number(i['lng'])),
                                    zoom: 14),
                                myLocationButtonEnabled: false,
                                markers: {
                                  Marker(
                                      markerId: const MarkerId('here'),
                                      position: LatLng(Hub.number(i['lat']),
                                          Hub.number(i['lng'])))
                                },
                              ),
                            ),
                          ),
                        if ((i['review_list'] as List).isNotEmpty || _maySay(mine)) ...[
                          Row(children: [
                            const Expanded(child: Heading('Reviews')),
                            if (_maySay(mine))
                              TextButton(
                                  onPressed: () async {
                                    if (await h.sheet<bool>(context, ReviewForm(h, widget.id)) == true) {
                                      again();
                                    }
                                  },
                                  child: const Text('Write a review')),
                          ]),
                          for (final r in Hub.list(i['review_list']))
                            Box(h,
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Expanded(
                                            child: Text('${r['name']}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w700))),
                                        Text('${'★' * r['stars']}',
                                            style: const TextStyle(
                                                color: Color(0xFFFFA000))),
                                      ]),
                                      if ('${r['text']}'.isNotEmpty)
                                        Text('${r['text']}'),
                                      Text('${r['at']}',
                                          style: TextStyle(
                                              fontSize: 12, color: h.faint)),
                                    ])),
                        ],
                      ]),
                ),
              ]),
            ),
            if (button != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                  child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                          onPressed: () => act(i), child: Text(button))),
                ),
              ),
          ]);
        }),
      );

  bool _maySay(dynamic mine) =>
      mine != null && const ['active', 'done'].contains(mine['status']);

  Widget _auction(Json i, Future<void> Function() again) => Box(h,
      margin: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.timer_outlined, color: h.strong),
          const SizedBox(width: 8),
          Countdown(i['seconds_left'] ?? 0,
              onDone: () => Future.delayed(const Duration(seconds: 1), again),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
        for (final b in Hub.list(i['bid_list']))
          Line(h, '${b['mine'] == true ? 'You' : b['name']}  ${b['at']}', h.money(b['amount'])),
        if ((i['bid_list'] as List).isEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('No bids yet. Be the first!',
                  style: TextStyle(color: h.faint))),
      ]));
}

class ReviewForm extends StatefulWidget {
  const ReviewForm(this.h, this.item, {super.key});
  final Hub h;
  final int item;

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final text = TextEditingController();
  int stars = 5;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('How was it?', style: Theme.of(context).textTheme.titleLarge),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var n = 1; n <= 5; n++)
            IconButton(
                tooltip: '$n stars',
                onPressed: () => setState(() => stars = n),
                icon: Icon(n <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 34, color: const Color(0xFFFFA000))),
        ]),
        TextField(
            controller: text,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Your words (optional)')),
        const SizedBox(height: 14),
        FilledButton(
            onPressed: () async {
              final r = await Hub.attempt(context,
                  () => widget.h.post('items/${widget.item}/review', {'stars': stars, 'text': text.text.trim()}));
              if (r != null && context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Send')),
      ]);
}
