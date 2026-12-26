// To parse this JSON data, do
//
//     final vendorType = vendorTypeFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

VendorType vendorTypeFromJson(String str) =>
    VendorType.fromJson(Safe.map(json.decode(str)));

String vendorTypeToJson(VendorType data) => json.encode(data.toJson());

class VendorType {
  VendorType({
    required this.id,
    required this.name,
    required this.description,
    required this.slug,
    required this.logo,
  });

  int id;
  String name;
  String? description;
  String slug;
  String logo;

  factory VendorType.fromJson(Map<String, dynamic> json) => VendorType(
        id: Safe.integer(json["id"] == null ? null : json["id"]),
        name: Safe.str(json["name"] == null ? null : json["name"]),
        description: json["description"] == null ? null : json["description"],
        slug: Safe.str(json["slug"] == null ? null : json["slug"]),
        logo: Safe.str(json["logo"] == null ? null : json["logo"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "slug": slug,
        "logo": logo,
      };
}
