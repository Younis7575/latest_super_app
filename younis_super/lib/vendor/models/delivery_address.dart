import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

DeliveryAddress deliveryAddressFromJson(String str) =>
    DeliveryAddress.fromJson(Safe.map(json.decode(str)));

String deliveryAddressToJson(DeliveryAddress data) =>
    json.encode(data.toJson());

class DeliveryAddress {
  DeliveryAddress({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
    this.address = "Current Location",
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.formattedDate,
    required this.photo,
    this.distance,
  });

  int id;
  String name;
  String address;
  String city;
  String state;
  String country;
  double latitude;
  double longitude;
  int isDefault;
  int userId;
  DateTime createdAt;
  DateTime updatedAt;
  String formattedDate;
  String photo;
  double? distance;

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) =>
      DeliveryAddress(
        id: Safe.integer(json["id"]),
        name: Safe.str(json["name"]),
        address: Safe.str(json["address"] ?? ""),
        city: Safe.str(json["city"] ?? ""),
        state: Safe.str(json["state"] ?? ""),
        country: Safe.str(json["country"] ?? ""),
        latitude: Safe.dbl(json["latitude"].toString()),
        longitude: Safe.dbl(json["longitude"].toString()),
        distance: json["distance"] == null
            ? null
            : double.parse(json["distance"].toString()),
        isDefault: Safe.integer(json["is_default"].toString()),
        userId: Safe.integer(json["user_id"].toString()),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
        formattedDate: Safe.str(json["formatted_date"]),
        photo: Safe.str(json["photo"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "city": city,
        "state": state,
        "country": country,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
        "distance": distance,
        "is_default": isDefault,
        "user_id": userId,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "formatted_date": formattedDate,
        "photo": photo,
      };

  //
  Map<String, dynamic> toSaveJson() => {
        "name": name,
        "address": address,
        "city": city,
        "state": state,
        "country": country,
        "latitude": latitude,
        "longitude": longitude,
        "is_default": isDefault,
      };

  bool get defaultDeliveryAddress => isDefault == 1;
}
