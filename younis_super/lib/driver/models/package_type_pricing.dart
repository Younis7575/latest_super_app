// To parse this JSON data, do
//
//     final packageTypePricing = packageTypePricingFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:supercharged/supercharged.dart';

PackageTypePricing packageTypePricingFromJson(String str) =>
    PackageTypePricing.fromJson(Safe.map(json.decode(str)));

String packageTypePricingToJson(PackageTypePricing data) =>
    json.encode(data.toJson());

class PackageTypePricing {
  PackageTypePricing({
    required this.id,
    required this.vendorId,
    required this.packageTypeId,
    required this.maxBookingDays,
    required this.sizePrice,
    required this.pricePerKg,
    required this.distancePrice,
    required this.pricePerKm,
    required this.fieldRequired,
  });

  int id;
  int vendorId;
  int packageTypeId;
  int maxBookingDays;
  double sizePrice;
  double pricePerKg;
  double distancePrice;
  double pricePerKm;
  bool fieldRequired;

  factory PackageTypePricing.fromJson(Map<String, dynamic> json) {
    return PackageTypePricing(
      id: Safe.integer(json["id"] == null ? null : json["id"]),
      vendorId: Safe.integer(json["vendor_id"]),
      packageTypeId: Safe.integer(json["package_type_id"]),
      maxBookingDays: json["max_booking_days"] == null
          ? 7
          : Safe.integer(json["max_booking_days"]),
      sizePrice: Safe.dbl(json["size_price"].toString()),
      pricePerKg: Safe.dbl(json["price_per_kg"].toString()),
      distancePrice: Safe.dbl(json["distance_price"].toString()),
      pricePerKm: Safe.dbl(json["price_per_km"].toString()),
      fieldRequired:
          Safe.flag(json["field_required"] == null ? true : json["field_required"]),
    );
  }
  Map<String, dynamic> toJson() => {
        "id": id,
        "vendor_id": vendorId,
        "package_type_id": packageTypeId,
        "max_booking_days": maxBookingDays,
        "size_price": sizePrice,
        "price_per_kg": pricePerKg,
        "distance_price": distancePrice,
        "price_per_km": pricePerKm,
        "field_required": fieldRequired,
      };
}
