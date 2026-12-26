

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

import 'package:fuodz/constants/app_colors.dart';

VendorType vendorTypeFromJson(String str) =>
    VendorType.fromJson(Safe.map(json.decode(str)));

String vendorTypeToJson(VendorType data) => json.encode(data.toJson());

class VendorType {
  VendorType({
    required this.id,
    required this.name,
    required this.description,
    required this.slug,
    required this.color,
    required this.isActive,
    required this.logo,
    required this.hasBanners,
    this.isHub = false,
  });

  int id;
  String name;
  String description;
  String slug;
  String color;
  int isActive;
  String logo;
  bool hasBanners;

  /// One of the apps that lib/hub shows; the server decides how it works.
  bool isHub;

  factory VendorType.fromJson(Map<String, dynamic> json) => VendorType(
        id: Safe.integer(json["id"] == null ? null : json["id"]),
        name: Safe.str(json["name"] == null ? null : json["name"]),
        description: Safe.str(json["description"] == null ? null : json["description"]),
        slug: Safe.str(json["slug"] == null ? null : json["slug"]),
        color: Safe.str(json["color"] == null
            ? AppColor.colorEnv("primaryColor")
            : (json["color"].toString().length == 7
                ? json["color"]
                : AppColor.colorEnv("primaryColor"))),
        isActive: Safe.integer(json["is_active"] == null ? null : json["is_active"]),
        logo: Safe.str(json["logo"] == null ? null : json["logo"]),
        hasBanners: Safe.flag(json["has_banners"] == null
            ? false
            : ((json["has_banners"] is bool)
                ? json["has_banners"]
                : int.parse(json["has_banners"].toString()) == 1)),
        isHub: json["is_hub"] == true,
      );

  bool get isProduct {
    return ["food", "grocery", "commerce", "e-commerce"]
        .contains(slug.toLowerCase());
  }

  bool get isService => ["service", "services"].contains(slug.toLowerCase());
  bool get isBooking => ["booking", "bookings"].contains(slug.toLowerCase());

  bool get isGrocery => slug == "grocery";

  bool get isFood => slug == "food";

  bool get isCommerce =>
      ["commerce", "e-commerce"].contains(slug.toLowerCase());

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "slug": slug,
        "is_active": isActive,
        "logo": logo,
        "has_banners": hasBanners ? 1 : 0,
        "is_hub": isHub,
      };

  //
  bool get authRequired {
    return ["taxi", "parcel", "package"].contains(slug);
  }
}
