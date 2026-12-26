import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:intl/intl.dart';

DateTime? at(dynamic v) => v == null ? null : DateTime.tryParse('$v');
String day(DateTime d) => DateFormat('d MMM yyyy').format(d);
String clock(DateTime d) => DateFormat('HH:mm').format(d);
String dayTime(DateTime d) => DateFormat('d MMM, HH:mm').format(d);
String isoDay(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

IconData kindIcon(String kind) => switch (kind) {
      'cart' => Icons.shopping_basket_outlined,
      'deal' => Icons.local_offer_outlined,
      'auction' => Icons.gavel,
      'classified' => Icons.sell_outlined,
      'courier' => Icons.local_shipping_outlined,
      'stay' => Icons.date_range,
      'hourly' => Icons.schedule,
      'slot' => Icons.event_available,
      'trip' => Icons.confirmation_number_outlined,
      'event' => Icons.celebration_outlined,
      'property' => Icons.home_work_outlined,
      'job' => Icons.work_outline,
      'course' => Icons.school_outlined,
      'bill' => Icons.receipt_long_outlined,
      _ => Icons.apps,
    };

class Pic extends StatelessWidget {
  const Pic(this.h, this.url,
      {super.key, this.w, this.height, this.radius = 0, this.icon});
  final Hub h;
  final String? url;
  final double? w, height;
  final double radius;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final empty = Container(
      width: w,
      height: height,
      color: h.strong.withOpacity(.12),
      child: Icon(icon ?? kindIcon(h.kind), color: h.strong),
    );
    // The backend's own line icons (hub-bills-0.png and so on) are shown whole, with air around them; photos fill the box.
    final lineIcon = RegExp(r'/hub-[^/]*\.png$').hasMatch(url ?? '');
    return ClipPath(
      clipper: radius == 0 ? null : CutCardClipper(cut: radius),
      child: (url ?? '').isEmpty
          ? empty
          : lineIcon
          ? Container(
              width: w,
              height: height,
              color: h.strong.withOpacity(.08),
              alignment: Alignment.center,
              child: FractionallySizedBox(
                widthFactor: .5,
                heightFactor: .5,
                child: CachedNetworkImage(
                    imageUrl: url!,
                    fit: BoxFit.contain,
                    errorWidget: (_, __, ___) => empty),
              ),
            )
          : CachedNetworkImage(
              imageUrl: url!,
              width: w,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                  width: w, height: height, color: h.text.withOpacity(.05)),
              errorWidget: (_, __, ___) => empty,
            ),
    );
  }
}

/// The outlined card with cut corners, as in E Commerce and Eats.
class Box extends StatelessWidget {
  const Box(this.h,
      {super.key,
      required this.child,
      this.onTap,
      this.pad = 14,
      this.color,
      this.margin = const EdgeInsets.only(bottom: 12)});
  final Hub h;
  final Widget child;
  final VoidCallback? onTap;
  final double pad;
  final Color? color;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Material(
          color: color ?? h.page,
          shape: SuperLook.cardShape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: EdgeInsets.all(pad), child: child),
          ),
        ),
      );
}

class Tag extends StatelessWidget {
  const Tag(this.text, this.color, {super.key, this.solid = false});
  final String text;
  final Color color;
  final bool solid;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
            color: solid ? color : color.withOpacity(.14),
            borderRadius: BorderRadius.circular(4)),
        child: Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: solid ? Hub.on(color) : color)),
      );
}

class Empty extends StatelessWidget {
  const Empty(this.h, this.text, {super.key, this.icon, this.action, this.onAction});
  final Hub h;
  final String text;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon ?? kindIcon(h.kind),
                size: 54, color: h.strong.withOpacity(.55)),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center, style: TextStyle(color: h.faint)),
            if (action != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(action!)),
            ],
          ]),
        ),
      );
}

/// Loads something, shows a wheel, an error with "try again", or the result. Pull down to load again.
class Loader<T> extends StatefulWidget {
  const Loader(this.h,
      {super.key, required this.load, required this.builder});
  final Hub h;
  final Future<T> Function() load;
  final Widget Function(BuildContext, T, Future<void> Function() again) builder;

  @override
  State<Loader<T>> createState() => LoaderState<T>();
}

class LoaderState<T> extends State<Loader<T>> {
  T? data;
  HubError? error;
  late String who = _who;

  String get _who => '${widget.h.user?['id']}-${widget.h.member != null}';

  @override
  void initState() {
    super.initState();
    widget.h.addListener(_changed);
    again();
  }

  @override
  void dispose() {
    widget.h.removeListener(_changed);
    super.dispose();
  }

  /// After a login or registration the lists look different.
  void _changed() {
    if (who == _who) return;
    who = _who;
    again();
  }

  Future<void> again() async {
    try {
      final d = await widget.load();
      if (mounted) {
        setState(() {
          data = d;
          error = null;
        });
      }
    } on HubError catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (error != null && data == null) {
      return Empty(widget.h, error!.message,
          icon: error!.code == 401 ? Icons.lock_outline : Icons.cloud_off,
          action: error!.code == 401
              ? 'Login'
              : error!.code == 403
                  ? 'Register'
                  : 'Try again', onAction: () async {
        if (error!.code == 401 || error!.code == 403) {
          if (!await widget.h.ready(context)) return;
        }
        await again();
      });
    }
    if (data == null) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
        onRefresh: again, child: widget.builder(context, data as T, again));
  }
}

/// Entries that belong to the user: asks for login and registration before the first load.
Future<List<Json>> loadList(Hub h, String path, [Json? q]) async =>
    Hub.list((await h.get(path, q))['data']);

class Stars extends StatelessWidget {
  const Stars(this.value, this.count, {super.key, required this.color});
  final double value;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => count == 0
      ? const SizedBox.shrink()
      : Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFA000)),
          Text(' ${value.toStringAsFixed(1)} ($count)',
              style: TextStyle(fontSize: 12, color: color)),
        ]);
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.top = 18});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 10),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class Line extends StatelessWidget {
  const Line(this.h, this.label, this.value, {super.key, this.bold = false});
  final Hub h;
  final String label, value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(label, style: TextStyle(color: h.faint))),
          const SizedBox(width: 12),
          Expanded(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      fontSize: bold ? 17 : 14,
                      fontWeight: bold ? FontWeight.w800 : FontWeight.w600))),
        ]),
      );
}

/// + and - with a number between them.
class Stepper2 extends StatelessWidget {
  const Stepper2(this.value, this.onChanged,
      {super.key, this.min = 1, this.max = 99});
  final int value, min, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton.filledTonal(
            tooltip: 'Less',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove, size: 18)),
        SizedBox(
            width: 34,
            child: Text('$value',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700))),
        IconButton.filledTonal(
            tooltip: 'More',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add, size: 18)),
      ]);
}

/// Names of icons that the admin panel can use.
IconData iconOf(String? name) =>
    const {
      'edit_note': Icons.edit_note,
      'spellcheck': Icons.spellcheck,
      'campaign': Icons.campaign,
      'summarize': Icons.summarize,
      'school': Icons.school,
      'restaurant_menu': Icons.restaurant_menu,
      'luggage': Icons.luggage,
      'weekend': Icons.weekend,
      'chair': Icons.chair,
      'table_restaurant': Icons.table_restaurant,
      'tv': Icons.tv,
      'bed': Icons.bed,
      'door_sliding': Icons.door_sliding,
      'desk': Icons.desk,
      'table_bar': Icons.table_bar,
      'yard': Icons.yard,
      'light': Icons.light,
      'kitchen': Icons.kitchen,
      'crop_square': Icons.crop_square,
      'local_laundry_service': Icons.local_laundry_service,
    }[name] ??
    Icons.auto_awesome;
