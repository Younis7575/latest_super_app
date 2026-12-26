import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fuodz/client/views/pages/auth/login.page.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

class HubError implements Exception {
  HubError(this.message, [this.code = 0]);
  final String message;
  final int code;

  @override
  String toString() => message;
}

/// One of the apps 40 and up: what the server says about it, its look, and its calls.
class Hub extends ChangeNotifier {
  Hub(this.slug);

  final String slug;
  Json info = {};

  /// item id + chosen options -> line of the cart
  final Map<String, Json> cart = {};

  String get name => info['name'] ?? '';
  String get kind => info['kind'] ?? '';
  String get style => info['style'] ?? 'grid';
  Json get config => Json.from(info['config'] ?? {});
  List<Json> get groups => list(info['groups']);
  List<Json> get fields => list(info['fields']);
  Json? get member => info['member'] == null ? null : Json.from(info['member']);
  Json? get user => info['user'] == null ? null : Json.from(info['user']);
  bool get canAdd => info['can_add'] == true;
  double get balance => number(info['balance']);

  // ---- look ----

  /// Every app looks like E Commerce and Eats; only the layout (`style`) is its own.
  Color get color => SuperLook.bar;
  Color get accent => SuperLook.green;

  static Color on(Color c) =>
      c.computeLuminance() > .42 ? const Color(0xFF1B1B1F) : Colors.white;

  Color get strong => SuperLook.mark;
  Color get page => SuperLook.page;
  Color get card => SuperLook.bar;
  Color get text => SuperLook.text;
  Color get faint => SuperLook.faint;

  static final ThemeData _theme = SuperLook.theme();
  ThemeData get theme => _theme;

  // ---- words and numbers ----

  static double number(dynamic v) => double.tryParse('${v ?? 0}') ?? 0;

  static List<Json> list(dynamic v) =>
      [for (final x in (v as List? ?? const [])) Json.from(x)];

  static String plain(num v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  String money(dynamic v) {
    final n = number(v);
    final parts = n.abs().toStringAsFixed(n == n.roundToDouble() ? 0 : 2).split('.');
    final whole = parts[0].replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '${n < 0 ? '-' : ''}${info['currency'] ?? ''}$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  // ---- calls ----

  static Future<Map<String, String>> headers() async {
    final token = await AuthServices.getAuthBearerToken();
    return {
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri uri(String path, [Json? query]) {
    final q = {
      for (final e in (query ?? {}).entries)
        if (e.value != null && '${e.value}'.isNotEmpty) e.key: '${e.value}'
    };
    return Uri.parse('${Api.host}/api/hub/$slug${path.isEmpty ? '' : '/$path'}')
        .replace(queryParameters: q.isEmpty ? null : q);
  }

  Future<Json> _read(Future<http.Response> Function() call) async {
    http.Response r;
    try {
      r = await call().timeout(const Duration(seconds: 60));
    } on HubError {
      rethrow;
    } catch (_) {
      throw HubError('No connection. Please check your internet and try again.');
    }
    Json body = {};
    try {
      final d = jsonDecode(utf8.decode(r.bodyBytes));
      body = d is Map ? Json.from(d) : {'data': d};
    } catch (_) {}
    if (r.statusCode >= 200 && r.statusCode < 300) return body;
    if (r.statusCode == 401) throw HubError('Please login first', 401);
    if (r.statusCode == 429 && body['message'] == 'Too Many Attempts.') {
      throw HubError('That was a bit fast. Please wait a minute.', 429);
    }
    throw HubError(
        '${body['message'] ?? 'Something went wrong (${r.statusCode})'}',
        r.statusCode);
  }

  Future<Json> get(String path, [Json? query]) =>
      _read(() async => http.get(uri(path, query), headers: await headers()));

  Future<Json> delete(String path) =>
      _read(() async => http.delete(uri(path), headers: await headers()));

  Future<Json> post(String path, [Json body = const {}, Map<String, File?> files = const {}]) =>
      _read(() async {
        final send = {
          for (final f in files.entries)
            if (f.value != null) f.key: f.value!
        };
        if (send.isEmpty) {
          return http.post(uri(path),
              headers: {...await headers(), 'Content-Type': 'application/json'},
              body: jsonEncode(body));
        }
        final r = http.MultipartRequest('POST', uri(path))
          ..headers.addAll(await headers());
        _flat(r.fields, null, body);
        for (final f in send.entries) {
          r.files.add(await http.MultipartFile.fromPath(f.key, f.value.path));
        }
        return http.Response.fromStream(await r.send());
      });

  /// Laravel reads lists and maps in a form as a[0][b].
  static void _flat(Map<String, String> out, String? key, dynamic v) {
    if (v is Map) {
      v.forEach((k, x) => _flat(out, key == null ? '$k' : '$key[$k]', x));
    } else if (v is List) {
      for (var i = 0; i < v.length; i++) {
        _flat(out, '$key[$i]', v[i]);
      }
    } else if (v != null) {
      out[key!] = v is bool ? (v ? '1' : '0') : '$v';
    }
  }

  Future<void> load() async {
    info = await get('');
    notifyListeners();
  }

  // ---- moving around ----

  /// New pages do not inherit the look of the page that opened them, so they get it here.
  Future<T?> open<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(MaterialPageRoute(
          builder: (_) => Theme(data: theme, child: page)));

  Future<T?> sheet<T>(BuildContext context, Widget child) =>
      showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: theme.bottomSheetTheme.backgroundColor,
        builder: (c) => Theme(
          data: theme,
          child: Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: child),
          ),
        ),
      );

  static void say(BuildContext context, Object message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$message')));
  }

  /// Runs a call and shows what went wrong. Null when it failed.
  static Future<T?> attempt<T>(
      BuildContext context, Future<T> Function() work) async {
    try {
      return await work();
    } on HubError catch (e) {
      if (context.mounted) await tell(context, e.message);
    }
    return null;
  }

  /// A dialog, because a message at the bottom would be hidden behind an open sheet.
  static Future<void> tell(BuildContext context, String message,
          {String? title}) =>
      showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: title == null ? null : Text(title),
          content: Text(message),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c), child: const Text('OK'))
          ],
        ),
      );

  static Future<bool> ask(BuildContext context, String question,
          {String yes = 'Yes'}) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(question),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('No')),
            FilledButton(
                onPressed: () => Navigator.pop(c, true), child: Text(yes)),
          ],
        ),
      ) ??
      false;

  /// True once somebody is signed in and registered in this app.
  Future<bool> ready(BuildContext context) async {
    if (!AuthServices.authenticated()) {
      await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => LoginPage(required: true)));
      if (!AuthServices.authenticated()) return false;
      if (context.mounted) await attempt(context, load);
    }
    if (member != null) return true;
    if (!context.mounted) return false;
    await sheet(context, JoinForm(this));
    return member != null;
  }
}

/// Registering as a customer, or as a seller where the app has sellers.
class JoinForm extends StatefulWidget {
  const JoinForm(this.h, {super.key, this.seller = false});
  final Hub h;
  final bool seller;

  @override
  State<JoinForm> createState() => _JoinFormState();
}

class _JoinFormState extends State<JoinForm> {
  final form = GlobalKey<FormState>();
  late final m = widget.h.member;
  late final t = {
    for (final k in ['name', 'phone', 'city', 'business', 'about'])
      k: TextEditingController(
          text: '${m?[k] ?? widget.h.user?[k] ?? ''}')
  };
  late bool seller = widget.seller || m?['partner'] != null;
  bool busy = false;

  @override
  void dispose() {
    for (final c in t.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> send() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final r = await Hub.attempt(context, () async {
      final r = await widget.h.post('join', {
        for (final e in t.entries)
          if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
        'as_partner': seller,
      });
      await widget.h.load();
      return r;
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (r != null) {
      Navigator.pop(context, true);
      // The form closing says enough; a message would lie on top of the next form's buttons.
      if (seller) Hub.say(context, r['message'] ?? 'You are registered');
    }
  }

  Widget field(String key, String label, {bool must = false, int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextFormField(
          controller: t[key],
          maxLines: lines,
          keyboardType: key == 'phone' ? TextInputType.phone : null,
          decoration: InputDecoration(labelText: label),
          validator: (v) =>
              must && (v ?? '').trim().isEmpty ? 'Please fill this in' : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    return Form(
      key: form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(h.member == null ? 'Join ${h.name}' : 'Your registration',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('You only do this once for this app.',
            style: TextStyle(color: h.faint)),
        field('name', 'Name', must: true),
        field('phone', 'Phone', must: true),
        field('city', 'City'),
        if (h.info['can_partner'] == true) ...[
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I also want to offer something'),
            value: seller,
            onChanged: m?['partner'] == 'approved'
                ? null
                : (v) => setState(() => seller = v),
          ),
          if (seller) ...[
            field('business', 'Name of your business', must: true),
            field('about', 'What do you offer?', lines: 3),
          ],
        ],
        const SizedBox(height: 18),
        FilledButton(
            onPressed: busy ? null : send,
            child: Text(busy
                ? 'Please wait...'
                : h.member == null
                    ? 'Register'
                    : 'Save')),
      ]),
    );
  }
}
