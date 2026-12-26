// To parse this JSON data, do
//
//     final vehicle = vehicleFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:supercharged/supercharged.dart';

Vehicle vehicleFromJson(String str) => Vehicle.fromJson(Safe.map(json.decode(str)));

String vehicleToJson(Vehicle data) => json.encode(data.toJson());

class Vehicle {
  Vehicle({
    required this.id,
    required this.carModelId,
    required this.driverId,
    required this.vehicleTypeId,
    required this.regNo,
    required this.color,
    required this.photo,
    required this.carModel,
    required this.vehicleType,
    required this.verified,
    this.isActive = 0,
  });

  int id;
  int carModelId;
  int driverId;
  int vehicleTypeId;
  String regNo;
  String color;
  int isActive;

  String photo;
  CarModel carModel;
  VehicleType vehicleType;
  bool verified;

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: Safe.integer(json["id"]),
      carModelId: Safe.integer(json["car_model_id"].toString()),
      driverId: Safe.integer(json["driver_id"].toString()),
      vehicleTypeId: Safe.integer(json["vehicle_type_id"].toString()),
      regNo: Safe.str(json["reg_no"]),
      color: Safe.str(json["color"]),
      // ignore: unnecessary_null_comparison
      isActive: Safe.integer(json["is_active"].toString()) == null
          ? 0
          : Safe.integer(json["is_active"].toString()),
      photo: Safe.str(json["photo"]),
      carModel: CarModel.fromJson(Safe.map(json["car_model"])),
      vehicleType: VehicleType.fromJson(Safe.map(json["vehicle_type"])),
      verified: Safe.flag(json["verified"] ?? false),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "car_model_id": carModelId,
        "driver_id": driverId,
        "vehicle_type_id": vehicleTypeId,
        "reg_no": regNo,
        "color": color,
        "is_active": isActive,
        "photo": photo,
        "car_model": carModel.toJson(),
        "vehicle_type": vehicleType.toJson(),
        "verified": verified,
      };
}

class CarModel {
  CarModel({
    required this.id,
    required this.name,
    required this.carMakeId,
    required this.carMake,
  });

  int id;
  String name;
  int carMakeId;
  CarMake? carMake;

  factory CarModel.fromJson(Map<String, dynamic> json) => CarModel(
        id: Safe.integer(json["id"]),
        name: Safe.str(json["name"]),
        carMakeId: Safe.integer(json["car_make_id"].toString()),
        carMake: json["car_make"] != null
            ? CarMake.fromJson(json["car_make"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "car_make_id": carMakeId,
        "car_make": carMake?.toJson(),
      };
}

class CarMake {
  CarMake({
    required this.id,
    required this.name,
  });

  int id;
  String name;

  factory CarMake.fromJson(Map<String, dynamic> json) => CarMake(
        id: Safe.integer(json["id"]),
        name: Safe.str(json["name"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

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
    required this.formattedDate,
    required this.photo,
  });

  int id;
  String name;
  String slug;
  double baseFare;
  double distanceFare;
  double timeFare;
  double minFare;
  int isActive;
  String formattedDate;
  String photo;

  factory VehicleType.fromJson(Map<String, dynamic> json) {
    return VehicleType(
      id: Safe.integer(json["id"]),
      name: Safe.str(json["name"]),
      slug: Safe.str(json["slug"]),
      baseFare: Safe.dbl(json["base_fare"]),
      distanceFare: Safe.dbl(json["distance_fare"]),
      timeFare: Safe.dbl(json["time_fare"]),
      minFare: Safe.dbl(json["min_fare"]),
      isActive: Safe.integer(json["is_active"].toString()),
      formattedDate: Safe.str(json["formatted_date"]),
      photo: Safe.str(json["photo"]),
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
        "is_active": isActive,
        "formatted_date": formattedDate,
        "photo": photo,
      };
}
