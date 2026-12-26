import 'package:fuodz/utils/safe.dart';
class Currency {
  int id;
  String code = "USD";
  String symbol = "\$";

  Currency({
    required this.id,
    required this.code,
    required this.symbol,
  });

  factory Currency.fromJSON(dynamic json) {
    final currency = Currency(
      id: Safe.integer(json["id"]),
      code: Safe.str(json["code"]),
      symbol: Safe.str(json["symbol"]),
    );
    return currency;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'symbol': symbol,
      };
}
