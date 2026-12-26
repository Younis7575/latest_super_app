import 'package:fuodz/utils/safe.dart';
class Currency {
  int? id;
  String code = "USD";
  String symbol = "\$";

  Currency();

  factory Currency.fromJSON(dynamic json) {
    final currency = Currency();
    currency.id = json["id"];
    currency.code = Safe.str(json["code"]);
    currency.symbol = Safe.str(json["symbol"]);
    return currency;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'symbol': symbol,
      };
}
