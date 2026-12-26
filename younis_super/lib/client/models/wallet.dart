import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

Wallet walletFromJson(String str) => Wallet.fromJson(Safe.map(json.decode(str)));

String walletToJson(Wallet data) => json.encode(data.toJson());

class Wallet {
  Wallet({
    this.balance,
    this.updatedAt,
  });

  double? balance;
  DateTime? updatedAt;

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        balance: json["balance"] == null
            ? null
            : double.parse(json["balance"].toString()),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "balance": balance == null ? null : balance,
        "updated_at": updatedAt == null ? null : updatedAt?.toIso8601String(),
      };
}
