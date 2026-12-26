// To parse this JSON data, do
//
//     final viewPopularModal = viewPopularModalFromJson(jsonString);

// ignore_for_file: file_names

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

ViewPopularModal viewPopularModalFromJson(String str) => ViewPopularModal.fromJson(Safe.map(json.decode(str)));

String viewPopularModalToJson(ViewPopularModal data) => json.encode(data.toJson());

class ViewPopularModal {
  String responseCode;
  String result;
  String responseMsg;
  String isBlock;
  String tax;
  String currency;
  List<RecommendCar> recommendCar;

  ViewPopularModal({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.isBlock,
    required this.tax,
    required this.currency,
    required this.recommendCar,
  });

  factory ViewPopularModal.fromJson(Map<String, dynamic> json) => ViewPopularModal(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
    isBlock: Safe.str(json["is_block"]),
    tax: Safe.str(json["tax"]),
    currency: Safe.str(json["currency"]),
    recommendCar: List<RecommendCar>.from(Safe.list(json["Recommend_car"]).map((x) => RecommendCar.fromJson(Safe.map(x)))),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
    "is_block": isBlock,
    "tax": tax,
    "currency": currency,
    "Recommend_car": List<dynamic>.from(recommendCar.map((x) => x.toJson())),
  };
}

class RecommendCar {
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
  String carTypeTitle;
  String carDistance;

  RecommendCar({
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
    required this.carTypeTitle,
    required this.carDistance,
  });

  factory RecommendCar.fromJson(Map<String, dynamic> json) => RecommendCar(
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
    carTypeTitle: Safe.str(json["car_type_title"]),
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
    "car_type_title": carTypeTitle,
    "car_distance": carDistance,
  };
}
