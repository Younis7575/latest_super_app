// To parse this JSON data, do
//
//     final referData = referDataFromJson(jsonString);

// ignore_for_file: file_names

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

ReferData referDataFromJson(String str) => ReferData.fromJson(Safe.map(json.decode(str)));

String referDataToJson(ReferData data) => json.encode(data.toJson());

class ReferData {
  String responseCode;
  String result;
  String responseMsg;
  String code;
  String signupcredit;
  String refercredit;

  ReferData({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.code,
    required this.signupcredit,
    required this.refercredit,
  });

  factory ReferData.fromJson(Map<String, dynamic> json) => ReferData(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
    code: Safe.str(json["code"]),
    signupcredit: Safe.str(json["signupcredit"]),
    refercredit: Safe.str(json["refercredit"]),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
    "code": code,
    "signupcredit": signupcredit,
    "refercredit": refercredit,
  };
}
