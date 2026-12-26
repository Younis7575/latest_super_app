// To parse this JSON data, do
//
//     final couponCheck = couponCheckFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

CouponCheck couponCheckFromJson(String str) => CouponCheck.fromJson(Safe.map(json.decode(str)));

String couponCheckToJson(CouponCheck data) => json.encode(data.toJson());

class CouponCheck {
  String responseCode;
  String result;
  String responseMsg;

  CouponCheck({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory CouponCheck.fromJson(Map<String, dynamic> json) => CouponCheck(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}
