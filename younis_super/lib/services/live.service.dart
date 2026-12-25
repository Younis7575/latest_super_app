import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' show Response;
import 'package:fuodz/services/http.service.dart';

/// Live data from our own backend: order status, driver position, new orders for a driver.
/// Every stream asks again after a few seconds and only speaks up when something changed.
/// It stops by itself when its subscription is cancelled.
class LiveService extends HttpService {
  static const _finished = ["delivered", "cancelled", "failed"];

  /// {"status": .., "driver_id": ..}; ends once the order is finished.
  Stream<Map<String, dynamic>> order(String? code) => _poll(
        "/live/order/$code",
        isLast: (data) => _finished.contains(data["status"]),
      );

  /// {"lat": .., "long": .., "rotation": ..}
  Stream<Map<String, dynamic>> driver(dynamic id) =>
      _poll("/live/driver/$id").map(
        (data) => data.map(
            (key, value) => MapEntry(key, double.tryParse("$value") ?? 0.0)),
      );

  /// The order that is offered to the signed-in driver now.
  Stream<Map<String, dynamic>> newOrder() =>
      _poll("/live/me", field: "new_order");

  /// {"online": 1, "free": 1, "new_order": ..}
  Future<Map<String, dynamic>> me() async => (await _data("/live/me"))!;

  Future<void> sendLocation(double lat, double long, double rotation) async {
    await post(
      "/live/location",
      {"lat": lat, "long": long, "rotation": rotation},
    );
  }

  Future<Map<String, dynamic>?> _data(String url) async {
    final Response response = await get(url);
    if (response.statusCode != 200) {
      throw "Live data ${response.statusCode}";
    }
    return response.data["data"] as Map<String, dynamic>?;
  }

  Stream<Map<String, dynamic>> _poll(
    String url, {
    String? field,
    bool Function(Map<String, dynamic> data)? isLast,
  }) {
    late StreamController<Map<String, dynamic>> controller;
    Timer? timer;
    String? last;
    bool busy = false;

    Future<void> ask() async {
      if (busy) return;
      busy = true;
      try {
        dynamic data = await _data(url);
        if (field != null) data = data?[field];
        final text = jsonEncode(data);
        if (text != last && !controller.isClosed && controller.hasListener) {
          last = text;
          if (data != null) {
            controller.add(Map<String, dynamic>.from(data));
            if (isLast?.call(data) ?? false) timer?.cancel();
          }
        }
      } catch (error) {
        // No connection just now; the next round tries again.
        print("live $url ==> $error");
      }
      busy = false;
    }

    controller = StreamController<Map<String, dynamic>>(
      onListen: () {
        timer = Timer.periodic(Duration(seconds: 4), (_) => ask());
        ask();
      },
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }
}
