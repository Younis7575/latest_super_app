// To parse this JSON data, do
//
//     final facilitylistModal = facilitylistModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

FacilitylistModal facilitylistModalFromJson(String str) => FacilitylistModal.fromJson(Safe.map(json.decode(str)));

String facilitylistModalToJson(FacilitylistModal data) => json.encode(data.toJson());

class FacilitylistModal {
  List<Facilitylist> facilitylist;
  String responseCode;
  String result;
  String responseMsg;

  FacilitylistModal({
    required this.facilitylist,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory FacilitylistModal.fromJson(Map<String, dynamic> json) => FacilitylistModal(
    facilitylist: List<Facilitylist>.from(Safe.list(json["facilitylist"]).map((x) => Facilitylist.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "facilitylist": List<dynamic>.from(facilitylist.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class Facilitylist {
  String id;
  String title;
  String img;

  Facilitylist({
    required this.id,
    required this.title,
    required this.img,
  });

  factory Facilitylist.fromJson(Map<String, dynamic> json) => Facilitylist(
    id: Safe.str(json["id"]),
    title: Safe.str(json["title"]),
    img: Safe.str(json["img"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "img": img,
  };
}
