
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:dartx/dartx.dart';
import 'package:fuodz/client/models/currency.dart';

VehicleType vehicleTypeFromJson(String str) =>
    VehicleType.fromJson(Safe.map(json.decode(str)));

String vehicleTypeToJson(VehicleType data) => json.encode(data.toJson());

class VehicleType {
  VehicleType({
    required this.id,
    required this.name,
    required this.slug,
    required this.baseFare,
    required this.distanceFare,
    required this.timeFare,
    required this.minFare,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.formattedDate,
    required this.photo,
    required this.total,
    required this.encrypted,
    required this.currency,
  });

  int id;
  String name;
  String slug;
  double baseFare;
  double distanceFare;
  double timeFare;
  double total;
  double minFare;
  int isActive;
  DateTime createdAt;
  DateTime updatedAt;
  String formattedDate;
  String photo;
  String? encrypted;
  Currency? currency;

  factory VehicleType.fromJson(Map<String, dynamic> json) {
    return VehicleType(
      id: Safe.integer(json["id"]),
      name: Safe.str(json["name"]),
      slug: Safe.str(json["slug"]),
      baseFare: Safe.dbl(json["base_fare"]),
      distanceFare: Safe.dbl(json["distance_fare"]),
      timeFare: Safe.dbl(json["time_fare"]),
      minFare: Safe.dbl(json["min_fare"]),
      total: Safe.dbl(json["total"]),
      isActive: Safe.integer(json["is_active"]),
      createdAt: Safe.date(Safe.str(json["created_at"])),
      updatedAt: Safe.date(Safe.str(json["updated_at"])),
      formattedDate: Safe.str(json["formatted_date"]),
      photo: Safe.str(json["photo"]),
      encrypted: json["encrypted"],
      currency:
          json["currency"] != null ? Currency.fromJSON(json["currency"]) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "slug": slug,
        "base_fare": baseFare,
        "distance_fare": distanceFare,
        "time_fare": timeFare,
        "min_fare": minFare,
        "total": total,
        "is_active": isActive,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "formatted_date": formattedDate,
        "photo": photo,
        "encrypted": encrypted,
        "currency": currency != null ? currency?.toJson() : null,
      };
}
