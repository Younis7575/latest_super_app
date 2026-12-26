// To parse this JSON data, do
//
//     final productCategory = productCategoryFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

ProductCategory productCategoryFromJson(String str) =>
    ProductCategory.fromJson(Safe.map(json.decode(str)));

String productCategoryToJson(ProductCategory data) =>
    json.encode(data.toJson());

class ProductCategory {
  ProductCategory({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.photo,
  });

  int id;
  int? categoryId;
  String name;
  String photo;

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: Safe.integer(json["id"] == null ? null : json["id"]),
        categoryId: json["category_id"] == null ? null : json["category_id"],
        name: Safe.str(json["name"] == null ? null : json["name"]),
        photo: Safe.str(json["photo"] == null ? null : json["photo"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "category_id": categoryId,
        "name": name,
        "photo": photo,
      };
}
