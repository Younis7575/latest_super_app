// To parse this JSON data, do
//
//     final brandModal = brandModalFromJson(jsonString);

// ignore_for_file: file_names

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

BrandModal brandModalFromJson(String str) => BrandModal.fromJson(Safe.map(json.decode(str)));

String brandModalToJson(BrandModal data) => json.encode(data.toJson());

class BrandModal {
  String responseCode;
  String result;
  String responseMsg;
  List<FeatureCar> featureCar;

  BrandModal({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.featureCar,
  });

  factory BrandModal.fromJson(Map<String, dynamic> json) => BrandModal(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
    featureCar: List<FeatureCar>.from(Safe.list(json["FeatureCar"]).map((x) => FeatureCar.fromJson(Safe.map(x)))),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
    "FeatureCar": List<dynamic>.from(featureCar.map((x) => x.toJson())),
  };
}

class FeatureCar {
  String id;
  String carTitle;
  String carImg;
  String carRating;
  String carNumber;
  String totalSeat;
  String carGear;
  String carRentPrice;
  String priceType;
  String engineHp;
  String fuelType;
  String carDistance;

  FeatureCar({
    required this.id,
    required this.carTitle,
    required this.carImg,
    required this.carRating,
    required this.carNumber,
    required this.totalSeat,
    required this.carGear,
    required this.carRentPrice,
    required this.priceType,
    required this.engineHp,
    required this.fuelType,
    required this.carDistance,
  });

  factory FeatureCar.fromJson(Map<String, dynamic> json) => FeatureCar(
    id: Safe.str(json["id"]),
    carTitle: Safe.str(json["car_title"]),
    carImg: Safe.str(json["car_img"]),
    carRating: Safe.str(json["car_rating"]),
    carNumber: Safe.str(json["car_number"]),
    totalSeat: Safe.str(json["total_seat"]),
    carGear: Safe.str(json["car_gear"]),
    carRentPrice: Safe.str(json["car_rent_price"]),
    priceType: Safe.str(json["price_type"]),
    engineHp: Safe.str(json["engine_hp"]),
    fuelType: Safe.str(json["fuel_type"]),
    carDistance: Safe.str(json["car_distance"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "car_title": carTitle,
    "car_img": carImg,
    "car_rating": carRating,
    "car_number": carNumber,
    "total_seat": totalSeat,
    "car_gear": carGear,
    "car_rent_price": carRentPrice,
    "price_type": priceType,
    "engine_hp": engineHp,
    "fuel_type": fuelType,
    "car_distance": carDistance,
  };
}
