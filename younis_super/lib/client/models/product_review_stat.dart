
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:supercharged/supercharged.dart';

ProductReviewStat productReviewStatFromJson(String str) =>
    ProductReviewStat.fromJson(Safe.map(json.decode(str)));

String productReviewStatToJson(ProductReviewStat data) =>
    json.encode(data.toJson());

class ProductReviewStat {
  ProductReviewStat({
    required this.count,
    required this.percentage,
    required this.rate,
  });

  int count;
  double percentage;
  double rate;

  factory ProductReviewStat.fromJson(Map<String, dynamic> json) =>
      ProductReviewStat(
        count: Safe.integer(json["count"]),
        percentage: json["percentage"].toString().toDouble() ?? 0.0,
        rate: json["rate"].toString().toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "percentage": percentage,
        "rate": rate,
      };
}
