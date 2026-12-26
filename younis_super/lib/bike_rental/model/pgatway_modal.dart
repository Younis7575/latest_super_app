// To parse this JSON data, do
//
//     final pGateway = pGatewayFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

PGateway pGatewayFromJson(String str) => PGateway.fromJson(Safe.map(json.decode(str)));

String pGatewayToJson(PGateway data) => json.encode(data.toJson());

class PGateway {
  List<Paymentdatum> paymentdata;
  String responseCode;
  String result;
  String responseMsg;

  PGateway({
    required this.paymentdata,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory PGateway.fromJson(Map<String, dynamic> json) => PGateway(
    paymentdata: List<Paymentdatum>.from(Safe.list(json["paymentdata"]).map((x) => Paymentdatum.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "paymentdata": List<dynamic>.from(paymentdata.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class Paymentdatum {
  String id;
  String title;
  String img;
  String attributes;
  String status;
  String subtitle;
  String pShow;

  Paymentdatum({
    required this.id,
    required this.title,
    required this.img,
    required this.attributes,
    required this.status,
    required this.subtitle,
    required this.pShow,
  });

  factory Paymentdatum.fromJson(Map<String, dynamic> json) => Paymentdatum(
    id: Safe.str(json["id"]),
    title: Safe.str(json["title"]),
    img: Safe.str(json["img"]),
    attributes: Safe.str(json["attributes"]),
    status: Safe.str(json["status"]),
    subtitle: Safe.str(json["subtitle"]),
    pShow: Safe.str(json["p_show"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "img": img,
    "attributes": attributes,
    "status": status,
    "subtitle": subtitle,
    "p_show": pShow,
  };
}
