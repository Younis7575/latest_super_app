// To parse this JSON data, do
//
//     final exploreModal = exploreModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

ExploreModal exploreModalFromJson(String str) => ExploreModal.fromJson(Safe.map(json.decode(str)));

String exploreModalToJson(ExploreModal data) => json.encode(data.toJson());

class ExploreModal {
  String responseCode;
  String result;
  String responseMsg;
  List<FeatureCar> featureCar;

  ExploreModal({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.featureCar,
  });

  factory ExploreModal.fromJson(Map<String, dynamic> json) => ExploreModal(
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
  String pickLat;
  String pickLng;
  String engineHp;
  String fuelType;
  String pickAddress;
  String carDistance;

  FeatureCar({
    required this.id,
    required this.carTitle,
    required this.carImg,
    required this.carRating,
    required this.carNumber,
    required this.totalSeat,
    required this.carGear,
    required this.pickLat,
    required this.pickLng,
    required this.engineHp,
    required this.fuelType,
    required this.pickAddress,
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
    pickLat: Safe.str(json["pick_lat"]),
    pickLng: Safe.str(json["pick_lng"]),
    engineHp: Safe.str(json["engine_hp"]),
    fuelType: Safe.str(json["fuel_type"]),
    pickAddress: Safe.str(json["pick_address"]),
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
    "pick_lat": pickLat,
    "pick_lng": pickLng,
    "engine_hp": engineHp,
    "fuel_type": fuelType,
    "pick_address": pickAddress,
    "car_distance": carDistance,
  };
}
