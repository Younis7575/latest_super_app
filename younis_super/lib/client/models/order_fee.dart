
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

import 'package:supercharged/supercharged.dart';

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

  factory OrderFee.fromJson(Map<String, dynamic> json) {
    return OrderFee(
      id: json["id"],
      name: Safe.str(json["name"] == null ? "" : json["name"]),
      amount:
          json["amount"] == null ? 0 : Safe.dbl(json["amount"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "amount": amount,
      };
}
