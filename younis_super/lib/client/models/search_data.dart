
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

import 'package:fuodz/client/models/tag.dart';

SearchData searchDataFromJson(String str) =>
    SearchData.fromJson(Safe.map(json.decode(str)));

String searchDataToJson(SearchData data) => json.encode(data.toJson());

class SearchData {
  SearchData({
    this.priceRange,
    this.tags,
  });

  List<double>? priceRange;
  List<Tag>? tags;

  factory SearchData.fromJson(Map<String, dynamic> json) => SearchData(
        priceRange: List<double>.from(
            Safe.list(json["price_range"]).map((x) => Safe.dbl(x.toString()))),
        tags: List<Tag>.from(Safe.list(json["tags"]).map((x) => Tag.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "price_range": priceRange == null
            ? []
            : List<dynamic>.from(priceRange!.map((x) => x)),
        "tags": tags == null
            ? []
            : List<dynamic>.from(tags!.map((x) => x.toJson())),
      };
}
