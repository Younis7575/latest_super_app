// To parse this JSON data, do
//
//     final packageTypePricing = packageTypePricingFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

import 'package:fuodz/vendor/models/package_type.dart';

PackageTypePricing packageTypePricingFromJson(String str) =>
    PackageTypePricing.fromJson(Safe.map(json.decode(str)));

String packageTypePricingToJson(PackageTypePricing data) =>
    json.encode(data.toJson());

class PackageTypePricing {
  PackageTypePricing({
    required this.id,
    required this.isActive,
    required this.vendorId,
    required this.packageTypeId,
    required this.maxBookingDays,
    required this.sizePrice,
    required this.pricePerKg,
    required this.distancePrice,
    required this.basePrice,
    required this.pricePerKm,
    required this.packageType,
    required this.autoReady,
    required this.extraFields,
  });

  int id;
  int isActive;
  int vendorId;
  int packageTypeId;
  int maxBookingDays;
  double sizePrice;
  double pricePerKg;
  double distancePrice;
  double basePrice;
  double pricePerKm;
  PackageType packageType;
  bool autoReady;
  bool extraFields;

  factory PackageTypePricing.fromJson(Map<String, dynamic> json) {
    return PackageTypePricing(
      id: Safe.integer(json["id"] == null ? null : json["id"]),
      vendorId: int.tryParse(json["vendor_id"].toString()) ?? 0,
      autoReady:
          (json["auto_assignment"] == null || json["auto_assignment"] == 0)
              ? false
              : true,
      extraFields:
          Safe.flag(json["field_required"] == null ? false : json["field_required"]),
      isActive: int.tryParse(json["is_active"].toString()) ?? 1,
      packageTypeId: int.tryParse(json["package_type_id"].toString()) ?? 0,
      maxBookingDays: int.tryParse(json["max_booking_days"].toString()) ?? 7,
      sizePrice: double.tryParse(json["size_price"].toString()) ?? 0,
      pricePerKg: double.tryParse(json["price_per_kg"].toString()) ?? 0,
      distancePrice: double.tryParse(json["distance_price"].toString()) ?? 0,
      pricePerKm: double.tryParse(json["price_per_km"].toString()) ?? 0,
      basePrice: double.tryParse(json["base_price"].toString()) ?? 0.00,
      packageType: PackageType.fromJson(Safe.map(json["package_type"])),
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
        "base_price": basePrice,
        "is_active": isActive,
        "price_per_km": pricePerKm,
        "package_type": packageType,
      };
}
