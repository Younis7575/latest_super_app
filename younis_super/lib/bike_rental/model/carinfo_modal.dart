// To parse this JSON data, do
//
//     final carInfo = carInfoFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

CarInfo carInfoFromJson(String str) => CarInfo.fromJson(Safe.map(json.decode(str)));

String carInfoToJson(CarInfo data) => json.encode(data.toJson());

class CarInfo {
  Carinfo carinfo;
  List<String> galleryImages;
  String responseCode;
  String result;
  String responseMsg;

  CarInfo({
    required this.carinfo,
    required this.galleryImages,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory CarInfo.fromJson(Map<String, dynamic> json) => CarInfo(
    carinfo: Carinfo.fromJson(Safe.map(json["carinfo"])),
    galleryImages: List<String>.from(Safe.list(json["Gallery_images"]).map((x) => x)),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "carinfo": carinfo.toJson(),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class Carinfo {
  String id;
  String typeId;
  String cityId;
  String brandId;
  String minHrs;
  String carTitle;
  List<String> carImg;
  String carRating;
  String carNumber;
  String totalSeat;
  String carGear;
  String totalKm;
  String pickLat;
  String pickLng;
  String pickAddress;
  String carDesc;
  String fuelType;
  String priceType;
  String engineHp;
  String carFacility;
  String facilityImg;
  String carTypeTitle;
  String carTypeImg;
  String carBrandTitle;
  String carBrandImg;
  String carRentPrice;
  String carRentPriceDriver;
  String carAc;
  int isFavorite;

  Carinfo({
    required this.id,
    required this.typeId,
    required this.cityId,
    required this.brandId,
    required this.minHrs,
    required this.carTitle,
    required this.carImg,
    required this.carRating,
    required this.carNumber,
    required this.totalSeat,
    required this.carGear,
    required this.totalKm,
    required this.pickLat,
    required this.pickLng,
    required this.pickAddress,
    required this.carDesc,
    required this.fuelType,
    required this.priceType,
    required this.engineHp,
    required this.carFacility,
    required this.facilityImg,
    required this.carTypeTitle,
    required this.carTypeImg,
    required this.carBrandTitle,
    required this.carBrandImg,
    required this.carRentPrice,
    required this.carRentPriceDriver,
    required this.carAc,
    required this.isFavorite,
  });

  factory Carinfo.fromJson(Map<String, dynamic> json) => Carinfo(
    id: Safe.str(json["id"]),
    typeId: Safe.str(json["type_id"]),
    cityId: Safe.str(json["city_id"]),
    brandId: Safe.str(json["brand_id"]),
    minHrs: Safe.str(json["min_hrs"]),
    carTitle: Safe.str(json["car_title"]),
    carImg: List<String>.from(Safe.list(json["car_img"]).map((x) => x)),
    carRating: Safe.str(json["car_rating"]),
    carNumber: Safe.str(json["car_number"]),
    totalSeat: Safe.str(json["total_seat"]),
    carGear: Safe.str(json["car_gear"]),
    totalKm: Safe.str(json["total_km"]),
    pickLat: Safe.str(json["pick_lat"]),
    pickLng: Safe.str(json["pick_lng"]),
    pickAddress: Safe.str(json["pick_address"]),
    carDesc: Safe.str(json["car_desc"]),
    fuelType: Safe.str(json["fuel_type"]),
    priceType: Safe.str(json["price_type"]),
    engineHp: Safe.str(json["engine_hp"]),
    carFacility: Safe.str(json["car_facility"]),
    facilityImg: Safe.str(json["facility_img"]),
    carTypeTitle: Safe.str(json["car_type_title"]),
    carTypeImg: Safe.str(json["car_type_img"]),
    carBrandTitle: Safe.str(json["car_brand_title"]),
    carBrandImg: Safe.str(json["car_brand_img"]),
    carRentPrice: Safe.str(json["car_rent_price"]),
    carRentPriceDriver: Safe.str(json["car_rent_price_driver"]),
    carAc: Safe.str(json["car_ac"]),
    isFavorite: Safe.integer(json["IS_FAVOURITE"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type_id": typeId,
    "city_id": cityId,
    "brand_id": brandId,
    "min_hrs": minHrs,
    "car_title": carTitle,
    "car_img": List<dynamic>.from(carImg.map((x) => x)),
    "car_rating": carRating,
    "car_number": carNumber,
    "total_seat": totalSeat,
    "car_gear": carGear,
    "total_km": totalKm,
    "pick_lat": pickLat,
    "pick_lng": pickLng,
    "pick_address": pickAddress,
    "car_desc": carDesc,
    "fuel_type": fuelType,
    "price_type": priceType,
    "engine_hp": engineHp,
    "car_facility": carFacility,
    "facility_img": facilityImg,
    "car_type_title": carTypeTitle,
    "car_type_img": carTypeImg,
    "car_brand_title": carBrandTitle,
    "car_brand_img": carBrandImg,
    "car_rent_price": carRentPrice,
    "car_rent_price_driver": carRentPriceDriver,
    "car_ac": carAc,
    'IS_FAVOURITE': isFavorite,
  };
}
