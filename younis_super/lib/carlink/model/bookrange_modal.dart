// To parse this JSON data, do
//
//     final bookRangeModal = bookRangeModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

BookRangeModal bookRangeModalFromJson(String str) => BookRangeModal.fromJson(Safe.map(json.decode(str)));

String bookRangeModalToJson(BookRangeModal data) => json.encode(data.toJson());

class BookRangeModal {
  List<Bookeddate> bookeddate;
  String responseCode;
  String result;
  String responseMsg;

  BookRangeModal({
    required this.bookeddate,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory BookRangeModal.fromJson(Map<String, dynamic> json) => BookRangeModal(
    bookeddate: List<Bookeddate>.from(Safe.list(json["bookeddate"]).map((x) => Bookeddate.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "bookeddate": List<dynamic>.from(bookeddate.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class Bookeddate {
  DateTime pickupDate;
  DateTime returnDate;

  Bookeddate({
    required this.pickupDate,
    required this.returnDate,
  });

  factory Bookeddate.fromJson(Map<String, dynamic> json) => Bookeddate(
    pickupDate: Safe.date(Safe.str(json["pickup_date"])),
    returnDate: Safe.date(Safe.str(json["return_date"])),
  );

  Map<String, dynamic> toJson() => {
    "pickup_date": "${pickupDate.year.toString().padLeft(4, '0')}-${pickupDate.month.toString().padLeft(2, '0')}-${pickupDate.day.toString().padLeft(2, '0')}",
    "return_date": "${returnDate.year.toString().padLeft(4, '0')}-${returnDate.month.toString().padLeft(2, '0')}-${returnDate.day.toString().padLeft(2, '0')}",
  };
}
