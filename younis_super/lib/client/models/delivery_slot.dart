
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

DeliverySlot deliverySlotFromJson(String str) =>
    DeliverySlot.fromJson(Safe.map(json.decode(str)));

String deliverySlotToJson(DeliverySlot data) => json.encode(data.toJson());

class DeliverySlot {
  DeliverySlot({
    required this.date,
    required this.times,
  });

  DateTime date;
  List<String> times;

  factory DeliverySlot.fromJson(Map<String, dynamic> json) => DeliverySlot(
        date: Safe.date(Safe.str(json["date"])),
        times: json["times"] == null
            ? []
            : List<String>.from(json["times"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "date": date.toIso8601String(),
        "times": List<dynamic>.from(times.map((x) => x)),
      };
}
