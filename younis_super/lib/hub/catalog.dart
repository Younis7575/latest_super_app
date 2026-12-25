import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/item.dart';
import 'package:fuodz/hub/play.dart';
import 'package:fuodz/hub/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Opens an entry the way its app works.
void openItem(BuildContext context, Hub h, Json i, {VoidCallback? back}) {
  final page = switch (h.kind) {
    'game' => GamePage(h, i),
    'lingo' => LingoPage(h, i),
    'mood' => ExercisePage(h, i),
    'ai' => AiPage(h, i),
    _ => ItemPage(h, i['id']),
  };
  h.open(context, page).then((_) => back?.call());
}

/// What an entry costs, in the words of the app.
String priceText(Hub h, Json i) {
  final p = Hub.number(i['price']);
  switch (h.kind) {
    case 'job':
      return '${i['meta']['salary'] ?? 'Salary by agreement'}';
    case 'bill':
    case 'game':
    case 'lingo':
    case 'mood':
    case 'ai':
    case 'radio':
      return '';
    case 'auction':
      return i['top_bid'] == null
          ? 'From ${h.money(p)}'
          : h.money(i['top_bid']);
  }
  if (p == 0) return 'Free';
  final unit = '${i['unit']}'.isNotEmpty ? i['unit'] : h.config['unit'];
  return '${h.money(p)}${unit == null ? '' : ' / $unit'}';
}

/// First page of the apps that have something on offer. `style` decides how it looks.
class CatalogTab extends StatefulWidget {
  const CatalogTab(this.h, {super.key});
  final Hub h;

  @override
  State<CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends State<CatalogTab> {
  final search = TextEditingController();
  final scroll = ScrollController();
  Timer? wait;
  int? group;
  String? sort;
  int page = 0, last = 1, ask = 0;
  List<Json> items = [];
  bool busy = true;
  String? error;

  Hub get h => widget.h;

  @override
  void initState() {
    super.initState();
    load(first: true);
    scroll.addListener(() {
      if (!busy && page < last && scroll.position.extentAfter < 500) load();
    });
  }

  @override
  void dispose() {
    wait?.cancel();
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> load({bool first = false}) async {
    final my = ++ask;
    setState(() => busy = true);
    try {
      final d = await h.get('items', {
        'q': search.text.trim(),
        'group': group,
        'sort': sort,
        'page': first ? 1 : page + 1,
      });
      // An older answer must not replace a newer one.
      if (!mounted || my != ask) return;
      setState(() {
        items = [if (!first) ...items, ...Hub.list(d['data'])];
        page = d['current_page'];
        last = d['last_page'];
        error = null;
        busy = false;
      });
    } on HubError catch (e) {
      if (mounted && my == ask) {
        setState(() {
          error = e.message;
          busy = false;
        });
      }
    }
  }

  Future<void> refresh() async {
    try {
      await h.load();
    } on HubError catch (_) {}
    await load(first: true);
  }

  void tap(Json i) => openItem(context, h, i, back: () => load(first: true));

  bool get browsing =>
      group == null && search.text.trim().isEmpty && sort == null;

  Widget searchField({Color? fill}) => TextField(
        controller: search,
        textInputAction: TextInputAction.search,
        onChanged: (_) {
          wait?.cancel();
          wait = Timer(const Duration(milliseconds: 450),
              () => mounted ? load(first: true) : null);
        },
        decoration: InputDecoration(
          hintText: 'Search ${h.name}',
          prefixIcon: const Icon(Icons.search),
          contentPadding: EdgeInsets.zero,
          fillColor: fill,
          suffixIcon: const {'cart', 'stay', 'hourly', 'trip', 'slot', 'property', 'classified'}.contains(h.kind)
              ? PopupMenuButton<String>(
                  tooltip: 'Sort',
                  icon: Icon(Icons.swap_vert, color: sort == null ? null : h.strong),
                  onSelected: (v) {
                    sort = v.isEmpty ? null : v;
                    load(first: true);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: '', child: Text('Recommended')),
                    PopupMenuItem(value: 'cheap', child: Text('Lowest price')),
                    PopupMenuItem(value: 'dear', child: Text('Highest price')),
                    PopupMenuItem(value: 'rating', child: Text('Best rated')),
                    PopupMenuItem(value: 'new', child: Text('Newest')),
                  ],
                )
              : null,
        ),
      );

  Widget chips() => h.groups.length < 2
      ? const SizedBox(height: 14)
      : SizedBox(
          height: 62,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            children: [
              for (final g in [
                {'id': null, 'name': 'All'},
                ...h.groups
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${g['name']}'),
                    selected: group == g['id'],
                    showCheckmark: false,
                    selectedColor: h.strong,
                    labelStyle: TextStyle(
                        color: group == g['id'] ? Hub.on(h.strong) : h.text),
                    onSelected: (_) {
                      group = g['id'] as int?;
                      load(first: true);
                    },
                  ),
                ),
            ],
          ),
        );

  // ---- the top of the page, different for every look ----

  Widget top() {
    final on = Hub.on(h.color);
    final featured = Hub.list(h.info['featured']);
    switch (h.style) {
      case 'lookbook':
        return Column(children: [
          if (featured.isNotEmpty && browsing)
            GestureDetector(
              onTap: () => tap(featured.first),
              child: Stack(alignment: Alignment.bottomLeft, children: [
                Pic(h, featured.first['photo'], w: double.infinity, height: 300),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 60, 20, 18),
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87])),
                  child: Text('${h.info['tagline']}'.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w300)),
                ),
              ]),
            ),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: searchField()),
        ]);
      case 'cover':
      case 'wide':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Text('${h.info['tagline']}',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800, color: h.strong)),
          ),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: searchField()),
          if (featured.isNotEmpty && browsing && h.style == 'cover')
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: SizedBox(
                height: 170,
                child: PageView(
                  controller: PageController(viewportFraction: .9),
                  children: [
                    for (final i in featured)
                      GestureDetector(
                        onTap: () => tap(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Stack(fit: StackFit.expand, children: [
                            Pic(h, i['photo'], radius: 22),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Tag(
                                    '${i['title']}  ${priceText(h, i)}',
                                    h.accent,
                                    solid: true),
                              ),
                            ),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ]);
      case 'map':
        return Column(children: [
          SizedBox(height: 260, child: map()),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: searchField()),
        ]);
      case 'list':
      case 'compact':
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: h.strong.withOpacity(.13),
                  borderRadius: BorderRadius.circular(18),
                  border: Border(left: BorderSide(color: h.strong, width: 5))),
              child: Text('${h.info['tagline']}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: h.text)),
            ),
            searchField(),
          ]),
        );
      default:
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  h.color,
                  Color.lerp(h.color, h.accent, h.style == 'grid' ? .35 : .55)!
                ]),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${h.info['tagline']}',
                style: TextStyle(
                    color: on, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            searchField(fill: h.card),
          ]),
        );
    }
  }

  Widget map() {
    final spots = [for (final i in items) if (i['lat'] != null) i];
    if (spots.isEmpty) return ColoredBox(color: h.text.withOpacity(.05));
    return GoogleMap(
      // A new list of places moves the camera to them.
      key: ValueKey(spots.map((i) => i['id']).join(',')),
      initialCameraPosition: CameraPosition(
          target: LatLng(
              spots.map((i) => Hub.number(i['lat'])).reduce((a, b) => a + b) /
                  spots.length,
              spots.map((i) => Hub.number(i['lng'])).reduce((a, b) => a + b) /
                  spots.length),
          zoom: 11.5),
      myLocationButtonEnabled: false,
      markers: {
        for (final i in spots)
          Marker(
            markerId: MarkerId('${i['id']}'),
            position: LatLng(Hub.number(i['lat']), Hub.number(i['lng'])),
            infoWindow: InfoWindow(
                title: '${i['title']}', snippet: priceText(h, i), onTap: () => tap(i)),
          ),
      },
    );
  }

  // ---- one entry, different for every look ----

  Widget heart(Json i) => i['saved'] == true
      ? Icon(Icons.favorite, size: 18, color: h.strong)
      : const SizedBox.shrink();

  Widget words(Json i, {bool sub = true}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${i['title']}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        if (sub && '${i['subtitle']}'.isNotEmpty)
          Text('${i['subtitle']}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: h.faint)),
      ]);

  Widget price(Json i) {
    final t = priceText(h, i);
    return t.isEmpty
        ? const SizedBox.shrink()
        : Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
            Text(t,
                style: TextStyle(
                    color: h.strong, fontSize: 15, fontWeight: FontWeight.w800)),
            if (i['old_price'] != null)
              Text(h.money(i['old_price']),
                  style: TextStyle(
                      fontSize: 12,
                      color: h.faint,
                      decoration: TextDecoration.lineThrough)),
          ]);
  }

  Widget tile(Json i, double ratio) => Box(h,
      margin: EdgeInsets.zero,
      pad: 0,
      onTap: () => tap(i),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          AspectRatio(
              aspectRatio: ratio,
              child: Pic(h, i['photo'], w: double.infinity, height: double.infinity)),
          Positioned(right: 8, top: 8, child: heart(i)),
          if (i['stock'] == 0)
            Positioned(
                left: 8, top: 8, child: Tag('Sold out', h.text, solid: true)),
        ]),
        Padding(
          padding: const EdgeInsets.all(11),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            words(i),
            const SizedBox(height: 5),
            price(i),
            Stars(Hub.number(i['stars']), i['reviews'], color: h.faint),
          ]),
        ),
      ]));

  Widget row(Json i) {
    final small = h.style == 'compact';
    final meta = Json.from(i['meta']);
    final hints = [
      if ('${i['address']}'.isNotEmpty) i['address'],
      if (h.kind == 'job') ...[meta['company'], meta['type']],
      if (meta['condition'] != null) meta['condition'],
      if (meta['report'] != null) 'Report in ${meta['report']}',
      if (meta['rx'] == 'yes') 'Prescription',
      if (meta['kw'] != null) '${meta['kw']} kW',
      if (meta['plug'] != null) meta['plug'],
      if (meta['covered'] == 'Yes') 'Covered',
      if (meta['genre'] != null) meta['genre'],
    ].whereType<Object>();
    return Box(h,
        onTap: () => tap(i),
        pad: 10,
        child: Row(children: [
          Pic(h, i['photo'], w: small ? 54 : 96, height: small ? 54 : 84, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              words(i),
              if (hints.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Wrap(spacing: 6, runSpacing: 4, children: [
                    for (final t in hints) Tag('$t', h.strong)
                  ]),
                ),
              price(i),
            ]),
          ),
          heart(i),
          Icon(Icons.chevron_right, color: h.faint),
        ]));
  }

  Widget cover(Json i) {
    final meta = Json.from(i['meta']);
    final from = at(i['starts_at']);
    final facts = [
      if (from != null) (Icons.event, dayTime(from)),
      if (meta['duration'] != null) (Icons.schedule, '${meta['duration']}'),
      if (meta['guests'] != null) (Icons.person_outline, '${meta['guests']}'),
      if (meta['beds'] != null) (Icons.bed_outlined, '${meta['beds']}'),
      if (meta['baths'] != null) (Icons.shower_outlined, '${meta['baths']}'),
      if (meta['area'] != null) (Icons.square_foot, '${meta['area']}'),
      if (meta['gear'] != null) (Icons.settings_outlined, '${meta['gear']}'),
      if (meta['fuel'] != null) (Icons.local_gas_station_outlined, '${meta['fuel']}'),
      if (meta['level'] != null) (Icons.signal_cellular_alt, '${meta['level']}'),
      if (meta['lessons'] != null)
        (Icons.menu_book, '${lines(meta['lessons']).length} lessons'),
      if ('${i['address']}'.isNotEmpty) (Icons.place_outlined, '${i['address']}'),
      if (meta['venue'] != null) (Icons.place_outlined, '${meta['venue']}'),
    ];
    return Box(h,
        pad: 0,
        onTap: () => tap(i),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Pic(h, i['photo'], w: double.infinity, height: 165),
            if (meta['deal'] != null)
              Positioned(
                  left: 12,
                  top: 12,
                  child: Tag(meta['deal'] == 'Rent' ? 'For rent' : 'For sale', h.accent,
                      solid: true)),
            Positioned(right: 12, top: 12, child: heart(i)),
          ]),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: words(i)),
                const SizedBox(width: 10),
                price(i),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 14, runSpacing: 6, children: [
                for (final (icon, t) in facts)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icon, size: 16, color: h.faint),
                    const SizedBox(width: 4),
                    Text(t, style: TextStyle(fontSize: 12.5, color: h.faint)),
                  ])
              ]),
              Stars(Hub.number(i['stars']), i['reviews'], color: h.faint),
            ]),
          ),
        ]));
  }

  Widget coupon(Json i) {
    final old = Hub.number(i['old_price']);
    final p = Hub.number(i['price']);
    final off = p == 0 && old > 0 ? 'FREE' : old > 0 ? '-${((1 - p / old) * 100).round()}%' : 'GIFT';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipPath(
        clipper: _Ticket(96),
        child: Material(
          color: h.card,
          child: InkWell(
            onTap: () => tap(i),
            child: SizedBox(
              height: 118,
              child: Row(children: [
                Container(
                  width: 96,
                  color: h.color,
                  alignment: Alignment.center,
                  child: Text(off,
                      style: TextStyle(
                          color: h.accent,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          words(i),
                          const SizedBox(height: 4),
                          price(i),
                          if (i['seconds_left'] != null)
                            Countdown(i['seconds_left'],
                                style: TextStyle(fontSize: 12, color: h.faint),
                                before: 'Ends in '),
                        ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget gavel(Json i) => Box(h,
      pad: 0,
      onTap: () => tap(i),
      child: Column(children: [
        Pic(h, i['photo'], w: double.infinity, height: 150),
        Container(
          color: h.accent,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(children: [
            Icon(Icons.timer_outlined, size: 17, color: Hub.on(h.accent)),
            const SizedBox(width: 6),
            Countdown(i['seconds_left'] ?? 0,
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: Hub.on(h.accent))),
            const Spacer(),
            Text('${i['bids']} bids',
                style: TextStyle(color: Hub.on(h.accent))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [Expanded(child: words(i)), price(i)]),
        ),
      ]));

  Widget pass(Json i) {
    final from = at(i['starts_at']), to = at(i['ends_at']);
    final m = Json.from(i['meta']);
    Widget end(String code, DateTime? t, CrossAxisAlignment a) =>
        Column(crossAxisAlignment: a, children: [
          Text(code,
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w900, color: h.strong)),
          Text(t == null ? '' : clock(t), style: TextStyle(color: h.faint)),
        ]);
    return Box(h,
        pad: 0,
        onTap: () => tap(i),
        child: Column(children: [
          Container(
            color: h.color,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Expanded(
                  child: Text('${i['subtitle']}  ${m['number'] ?? ''}',
                      style: TextStyle(color: Hub.on(h.color)))),
              Text(from == null ? '' : day(from),
                  style: TextStyle(color: Hub.on(h.color))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(children: [
              end('${m['from'] ?? '-'}', from, CrossAxisAlignment.start),
              Expanded(
                  child: Row(children: [
                const SizedBox(width: 12),
                Expanded(child: Divider(color: h.faint)),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(Icons.flight, color: h.accent)),
                Expanded(child: Divider(color: h.faint)),
                const SizedBox(width: 12),
              ])),
              end('${m['to'] ?? '-'}', to, CrossAxisAlignment.end),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(children: [
              Expanded(
                  child: Text('${i['title']}', style: TextStyle(color: h.faint))),
              price(i),
            ]),
          ),
        ]));
  }

  Widget wide(Json i, int n) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          color: Color.lerp(n.isEven ? h.color : h.accent, h.card, .78),
          child: InkWell(
            onTap: () => tap(i),
            child: SizedBox(
              height: 122,
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          words(i),
                          const SizedBox(height: 6),
                          price(i),
                          if (h.kind == 'mood')
                            Text('${i['meta']['minutes'] ?? 1} minutes',
                                style: TextStyle(color: h.strong)),
                        ]),
                  ),
                ),
                Pic(h, i['photo'], w: 130, height: 122),
              ]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final two = h.style == 'grid' || h.style == 'lookbook';
    return RefreshIndicator(
      onRefresh: refresh,
      child: CustomScrollView(
        controller: scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(child: top()),
          SliverToBoxAdapter(child: chips()),
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()))
                  : error != null
                      ? Empty(h, error!,
                          icon: Icons.cloud_off,
                          action: 'Try again',
                          onAction: () => load(first: true))
                      : Empty(h, browsing ? 'Nothing here yet' : 'Nothing found'),
            )
          else if (two)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: (items.length + 1) ~/ 2,
                itemBuilder: (_, n) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final k in [0, 1]) ...[
                          if (k == 1) const SizedBox(width: 12),
                          Expanded(
                              child: 2 * n + k < items.length
                                  ? tile(items[2 * n + k],
                                      h.style == 'lookbook' ? .8 : 1.25)
                                  : const SizedBox()),
                        ]
                      ]),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (_, n) => switch (h.style) {
                  'cover' => cover(items[n]),
                  'coupon' => coupon(items[n]),
                  'gavel' => gavel(items[n]),
                  'pass' => pass(items[n]),
                  'wide' => wide(items[n], n),
                  _ => row(items[n]),
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Lines of a text field from the admin panel.
List<String> lines(dynamic v) => [
      for (final l in '${v ?? ''}'.split('\n'))
        if (l.trim().isNotEmpty) l.trim()
    ];

class _Ticket extends CustomClipper<Path> {
  _Ticket(this.x);
  final double x;

  @override
  Path getClip(Size s) => Path.combine(
        PathOperation.difference,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              Offset.zero & s, const Radius.circular(16))),
        Path()
          ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 10))
          ..addOval(Rect.fromCircle(center: Offset(x, s.height), radius: 10)),
      );

  @override
  bool shouldReclip(_Ticket old) => old.x != x;
}

/// Counts down from the seconds the server sent, so a wrong clock on the phone does not matter.
class Countdown extends StatefulWidget {
  const Countdown(this.seconds, {super.key, this.style, this.before = '', this.onDone});
  final int seconds;
  final TextStyle? style;
  final String before;
  final VoidCallback? onDone;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  final Stopwatch watch = Stopwatch()..start();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (widget.seconds - watch.elapsed.inSeconds <= 0) {
        t.cancel();
        widget.onDone?.call();
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(Countdown old) {
    super.didUpdateWidget(old);
    if (old.seconds != widget.seconds) watch.reset();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = (widget.seconds - watch.elapsed.inSeconds).clamp(0, 1 << 31);
    String two(int n) => n.toString().padLeft(2, '0');
    final d = s ~/ 86400;
    final text = s == 0
        ? 'Ended'
        : '${widget.before}${d > 0 ? '${d}d ' : ''}${two(s % 86400 ~/ 3600)}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
    return Text(text, style: widget.style);
  }
}
