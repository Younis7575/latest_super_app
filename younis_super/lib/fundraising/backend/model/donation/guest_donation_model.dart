// To parse this JSON data, do
//
//     final guestDonationInfoModel = guestDonationInfoModelFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

GuestDonationInfoModel guestDonationInfoModelFromJson(String str) =>
    GuestDonationInfoModel.fromJson(Safe.map(json.decode(str)));

String guestDonationInfoModelToJson(GuestDonationInfoModel data) =>
    json.encode(data.toJson());

class GuestDonationInfoModel {
  GuestDonationInfoModel({
    required this.message,
    required this.data,
  });

  Message message;
  List<Datum> data;

  factory GuestDonationInfoModel.fromJson(Map<String, dynamic> json) =>
      GuestDonationInfoModel(
        message: Message.fromJson(Safe.map(json["message"])),
        data: List<Datum>.from(Safe.list(json["data"]).map((x) => Datum.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class Datum {
  Datum({
    required this.alias,
    required this.name,
    required this.type,
    this.amount,
  });

  String alias;
  String name;
  String type;
  dynamic amount;

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        alias: Safe.str(json["alias"]),
        name: Safe.str(json["name"]),
        type: Safe.str(json["type"]),
        amount: json["amount"],
      );

  Map<String, dynamic> toJson() => {
        "alias": alias,
        "name": name,
        "type": type,
        "amount": amount,
      };
}

class Message {
  Message({
    required this.success,
  });

  List<String> success;

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(Safe.list(json["success"]).map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
