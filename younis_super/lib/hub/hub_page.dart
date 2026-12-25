import 'package:flutter/material.dart';
import 'package:fuodz/hub/catalog.dart';
import 'package:fuodz/hub/hub.dart';
import 'package:fuodz/hub/money.dart';
import 'package:fuodz/hub/order.dart';
import 'package:fuodz/hub/orders.dart';
import 'package:fuodz/hub/personal.dart';
import 'package:fuodz/hub/play.dart';
import 'package:fuodz/hub/talk.dart';
import 'package:fuodz/hub/widgets.dart';

/// Frame of the apps 40 and up. The server says what kind of app it is and how it looks.
class HubPage extends StatefulWidget {
  const HubPage(this.slug, this.name, {super.key});
  final String slug, name;

  @override
  State<HubPage> createState() => _HubPageState();
}

class _HubPageState extends State<HubPage> {
  late final h = Hub(widget.slug);
  int tab = 0;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    h.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => error = null);
    try {
      await h.load();
    } on HubError catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  List<(IconData, String, Widget Function())> get tabs {
    Widget catalog() => CatalogTab(h);
    final me = (Icons.person_outline, 'Me', () => AccountTab(h) as Widget);
    (IconData, String, Widget Function()) mine(IconData i, String t) => (i, t, () => OrderList(h) as Widget);
    return switch (h.kind) {
      'cart' => [(Icons.storefront_outlined, 'Shop', catalog), mine(Icons.receipt_long_outlined, 'Orders'), me],
      'deal' => [(Icons.local_offer_outlined, 'Deals', catalog), mine(Icons.confirmation_number_outlined, 'My vouchers'), me],
      'auction' => [(Icons.gavel, 'Auctions', catalog), mine(Icons.front_hand_outlined, 'My bids'), me],
      'classified' => [(Icons.sell_outlined, 'Ads', catalog), mine(Icons.handshake_outlined, 'My offers'), me],
      'courier' => [(Icons.local_shipping_outlined, 'Send', () => CourierTab(h)), mine(Icons.route_outlined, 'Track'), me],
      'stay' => [(Icons.search, 'Find', catalog), mine(Icons.event_note_outlined, 'My bookings'), me],
      'hourly' => [(Icons.map_outlined, 'Map', catalog), mine(Icons.schedule, 'Reserved'), me],
      'slot' => [(Icons.grid_view, 'Services', catalog), mine(Icons.event_available_outlined, 'Visits'), me],
      'trip' => [(Icons.explore_outlined, 'Explore', catalog), mine(Icons.airplane_ticket_outlined, 'My trips'), me],
      'event' => [(Icons.celebration_outlined, 'Events', catalog), mine(Icons.confirmation_number_outlined, 'My tickets'), me],
      'property' => [(Icons.home_work_outlined, 'Homes', catalog), mine(Icons.calendar_month_outlined, 'My visits'), me],
      'job' => [(Icons.work_outline, 'Jobs', catalog), mine(Icons.send_outlined, 'Applied'), me],
      'course' => [(Icons.school_outlined, 'Courses', catalog), mine(Icons.menu_book_outlined, 'My courses'), me],
      'bill' => [(Icons.receipt_long_outlined, 'Bills', catalog), mine(Icons.history, 'Paid'), me],
      'transfer' => [(Icons.send_outlined, 'Send', () => TransferTab(h)), mine(Icons.history, 'Sent'), (Icons.swap_vert, 'All payments', () => MoneyList(h)), me],
      'wallet' => [(Icons.account_balance_wallet_outlined, 'Wallet', () => WalletTab(h)), (Icons.swap_vert, 'Payments', () => MoneyList(h)), me],
      'mood' => [(Icons.mood, 'Diary', () => MoodTab(h)), (Icons.self_improvement, 'Exercises', catalog), me],
      'ai' => [(Icons.auto_awesome, 'Tools', catalog), (Icons.history, 'Answers', () => AnswersTab(h)), me],
      'game' => [(Icons.sports_esports_outlined, 'Games', catalog), me],
      'lingo' => [(Icons.translate, 'Lessons', catalog), me],
      'radio' => [(Icons.radio, 'Radio', () => RadioTab(h)), me],
      'health' => [(Icons.folder_shared_outlined, 'Records', () => HealthTab(h)), me],
      'tasks' => [(Icons.task_alt, 'Tasks', () => TasksTab(h)), me],
      'files' => [(Icons.cloud_outlined, 'Files', () => FilesTab(h)), me],
      'notes' => [(Icons.sticky_note_2_outlined, 'Notes', () => NotesTab(h)), me],
      'planner' => [(Icons.design_services_outlined, 'Rooms', () => PlannerTab(h)), me],
      'translate' => [(Icons.translate, 'Translate', () => TranslateTab(h)), me],
      'chat' => [(Icons.forum_outlined, 'Chats', () => ChatsTab(h)), me],
      'call' => [(Icons.video_call_outlined, 'Calls', () => CallsTab(h)), me],
      _ => [(Icons.apps, 'Home', catalog), me],
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: h,
      builder: (context, _) {
        if (h.info.isEmpty) {
          return Theme(
            data: ThemeData(useMaterial3: true),
            child: Scaffold(
              appBar: AppBar(title: Text(widget.name)),
              body: error == null ? const Center(child: CircularProgressIndicator()) : Empty(h, error!, icon: Icons.cloud_off, action: 'Try again', onAction: load),
            ),
          );
        }
        final all = tabs;
        // The coloured heads continue behind the title.
        final painted = tab == 0 && const {'grid', 'coupon'}.contains(h.style) && const {'cart', 'deal', 'slot', 'bill', 'game', 'lingo', 'ai'}.contains(h.kind);
        return Theme(
          data: h.theme,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: painted ? h.color : null,
              foregroundColor: painted ? Hub.on(h.color) : null,
              title: Text(h.style == 'lookbook' ? h.name.toUpperCase() : h.name, style: h.style == 'lookbook' ? const TextStyle(letterSpacing: 5, fontWeight: FontWeight.w300) : const TextStyle(fontWeight: FontWeight.w800)),
              actions: [if (h.kind == 'cart') CartButton(h)],
            ),
            // Only the tab decides here: logging in or registering must not close the page that asked for it.
            body: KeyedSubtree(key: ValueKey(tab), child: all[tab].$3()),
            bottomNavigationBar: NavigationBar(
              backgroundColor: h.card,
              indicatorColor: h.strong.withOpacity(.2),
              selectedIndex: tab,
              onDestinationSelected: (n) => setState(() => tab = n),
              destinations: [for (final t in all) NavigationDestination(icon: Icon(t.$1), label: t.$2)],
            ),
          ),
        );
      });
}
