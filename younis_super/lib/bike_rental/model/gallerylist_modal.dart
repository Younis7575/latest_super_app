// To parse this JSON data, do
//
//     final galleryListmodal = galleryListmodalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

GalleryListmodal galleryListmodalFromJson(String str) => GalleryListmodal.fromJson(Safe.map(json.decode(str)));

String galleryListmodalToJson(GalleryListmodal data) => json.encode(data.toJson());

class GalleryListmodal {
  String responseCode;
  String result;
  String responseMsg;
  List<Gallerylist> gallerylist;

  GalleryListmodal({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.gallerylist,
  });

  factory GalleryListmodal.fromJson(Map<String, dynamic> json) => GalleryListmodal(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
    gallerylist: List<Gallerylist>.from(Safe.list(json["gallerylist"]).map((x) => Gallerylist.fromJson(Safe.map(x)))),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
    "gallerylist": List<dynamic>.from(gallerylist.map((x) => x.toJson())),
  };
}

class Gallerylist {
  String id;
  String img;
  String carTitle;

  Gallerylist({
    required this.id,
    required this.img,
    required this.carTitle,
  });

  factory Gallerylist.fromJson(Map<String, dynamic> json) => Gallerylist(
    id: Safe.str(json["id"]),
    img: Safe.str(json["img"]),
    carTitle: Safe.str(json["car_title"])
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "img": img,
    "car_title": carTitle,
  };
}
