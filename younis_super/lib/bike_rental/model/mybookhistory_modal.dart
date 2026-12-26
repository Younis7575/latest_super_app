// To parse this JSON data, do
//
//     final myBookingHistoryModal = myBookingHistoryModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

MyBookingHistoryModal myBookingHistoryModalFromJson(String str) => MyBookingHistoryModal.fromJson(Safe.map(json.decode(str)));

String myBookingHistoryModalToJson(MyBookingHistoryModal data) => json.encode(data.toJson());

class MyBookingHistoryModal {
  List<BookHistory> bookHistory;
  String responseCode;
  String result;
  String responseMsg;

  MyBookingHistoryModal({
    required this.bookHistory,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory MyBookingHistoryModal.fromJson(Map<String, dynamic> json) => MyBookingHistoryModal(
    bookHistory: List<BookHistory>.from(Safe.list(json["book_history"]).map((x) => BookHistory.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "book_history": List<dynamic>.from(bookHistory.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class BookHistory {
  String bookId;
  String carTitle;
  String carNumber;
  String carImg;
  String totalDayOrHr;
  String cityTitle;
  String carRating;
  String priceType;
  String carPrice;
  String engineHp;
  String fuelType;
  String totalSeat;
  String carGear;
  String oTotal;
  String wallAmt;
  String couAmt;
  DateTime pickupDate;
  String pickupTime;
  DateTime returnDate;
  String returnTime;

  BookHistory({
    required this.bookId,
    required this.carTitle,
    required this.carNumber,
    required this.carImg,
    required this.totalDayOrHr,
    required this.cityTitle,
    required this.carRating,
    required this.priceType,
    required this.carPrice,
    required this.engineHp,
    required this.fuelType,
    required this.totalSeat,
    required this.carGear,
    required this.oTotal,
    required this.wallAmt,
    required this.couAmt,
    required this.pickupDate,
    required this.pickupTime,
    required this.returnDate,
    required this.returnTime,
  });

  factory BookHistory.fromJson(Map<String, dynamic> json) => BookHistory(
    bookId: Safe.str(json["book_id"]),
    carTitle: Safe.str(json["car_title"]),
    carNumber: Safe.str(json["car_number"]),
    carImg: Safe.str(json["car_img"]),
    totalDayOrHr: Safe.str(json["total_day_or_hr"]),
    cityTitle: Safe.str(json["city_title"]),
    carRating: Safe.str(json["car_rating"]),
    priceType: Safe.str(json["price_type"]),
    carPrice: Safe.str(json["car_price"]),
    engineHp: Safe.str(json["engine_hp"]),
    fuelType: Safe.str(json["fuel_type"]),
    totalSeat: Safe.str(json["total_seat"]),
    carGear: Safe.str(json["car_gear"]),
    oTotal: Safe.str(json["o_total"]),
    wallAmt: Safe.str(json["wall_amt"]),
    couAmt: Safe.str(json["cou_amt"]),
    pickupDate: Safe.date(Safe.str(json["pickup_date"])),
    pickupTime: Safe.str(json["pickup_time"]),
    returnDate: Safe.date(Safe.str(json["return_date"])),
    returnTime: Safe.str(json["return_time"]),
  );

  Map<String, dynamic> toJson() => {
    "book_id": bookId,
    "car_title": carTitle,
    "car_number": carNumber,
    "car_img": carImg,
    "total_day_or_hr": totalDayOrHr,
    "city_title": cityTitle,
    "car_rating": carRating,
    "price_type": priceType,
    "car_price": carPrice,
    "engine_hp": engineHp,
    "fuel_type": fuelType,
    "total_seat": totalSeat,
    "car_gear": carGear,
    "o_total": oTotal,
    "wall_amt": wallAmt,
    "cou_amt": couAmt,
    "pickup_date": "${pickupDate.year.toString().padLeft(4, '0')}-${pickupDate.month.toString().padLeft(2, '0')}-${pickupDate.day.toString().padLeft(2, '0')}",
    "pickup_time": pickupTime,
    "return_date": "${returnDate.year.toString().padLeft(4, '0')}-${returnDate.month.toString().padLeft(2, '0')}-${returnDate.day.toString().padLeft(2, '0')}",
    "return_time": returnTime,
  };
}
