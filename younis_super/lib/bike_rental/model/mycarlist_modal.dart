// To parse this JSON data, do
//
//     final myCarListModal = myCarListModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

MyCarListModal myCarListModalFromJson(String str) => MyCarListModal.fromJson(Safe.map(json.decode(str)));

String myCarListModalToJson(MyCarListModal data) => json.encode(data.toJson());

class MyCarListModal {
  String responseCode;
  String result;
  String responseMsg;
  List<Mycarlist> mycarlist;

  MyCarListModal({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.mycarlist,
  });

  factory MyCarListModal.fromJson(Map<String, dynamic> json) => MyCarListModal(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
    mycarlist: List<Mycarlist>.from(Safe.list(json["mycarlist"]).map((x) => Mycarlist.fromJson(Safe.map(x)))),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
    "mycarlist": List<dynamic>.from(mycarlist.map((x) => x.toJson())),
  };
}

class Mycarlist {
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
  String carStatus;
  String carAc;
  String driverName;
  String driverMobile;
  String carFacility;
  String carType;
  String carBrand;
  String minHrs;
  String carAvailable;
  String carRentPrice;
  String carRentPriceDriver;
  String priceType;
  String carDesc;
  String totalKm;
  int totalGallery;

  Mycarlist({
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
    required this.carStatus,
    required this.carAc,
    required this.driverName,
    required this.driverMobile,
    required this.carFacility,
    required this.carType,
    required this.carBrand,
    required this.minHrs,
    required this.carAvailable,
    required this.carRentPrice,
    required this.carRentPriceDriver,
    required this.priceType,
    required this.carDesc,
    required this.totalKm,
    required this.totalGallery,
  });

  factory Mycarlist.fromJson(Map<String, dynamic> json) => Mycarlist(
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
    carStatus: Safe.str(json["car_status"]),
    carAc: Safe.str(json["car_ac"]),
    driverName: Safe.str(json["driver_name"]),
    driverMobile: Safe.str(json["driver_mobile"]),
    carFacility: Safe.str(json["car_facility"]),
    carType: Safe.str(json["car_type"]),
    carBrand: Safe.str(json["car_brand"]),
    minHrs: Safe.str(json["min_hrs"]),
    carAvailable: Safe.str(json["car_available"]),
    carRentPrice: Safe.str(json["car_rent_price"]),
    carRentPriceDriver: Safe.str(json["car_rent_price_driver"]),
    priceType: Safe.str(json["price_type"]),
    carDesc: Safe.str(json["car_desc"]),
    totalKm: Safe.str(json["total_km"]),
    totalGallery: Safe.integer(json["total_gallery"]),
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
    "car_status": carStatus,
    "car_ac": carAc,
    "driver_name": driverName,
    "driver_mobile": driverMobile,
    "car_facility": carFacility,
    "car_type": carType,
    "car_brand": carBrand,
    "min_hrs": minHrs,
    "car_available": carAvailable,
    "car_rent_price": carRentPrice,
    "car_rent_price_driver": carRentPriceDriver,
    "price_type": priceType,
    "car_desc": carDesc,
    "total_km": totalKm,
    "total_gallery": totalGallery,
  };
}
