// To parse this JSON data, do
//
//     final OrderFee = feeFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

OrderFee feeFromJson(String str) => OrderFee.fromJson(Safe.map(json.decode(str)));

String feeToJson(OrderFee data) => json.encode(data.toJson());

class OrderFee {
  OrderFee({
    required this.id,
    required this.name,
    required this.amount,
  });

  int? id;
  String name;
  double amount;

  factory OrderFee.fromJson(Map<String, dynamic> json) => OrderFee(
        id: json["id"],
        name: Safe.str(json["name"]),
        amount: Safe.dbl(json["amount"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "amount": amount,
      };
}
