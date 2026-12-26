// To parse this JSON data, do
//
//     final donationBalanceModel = donationBalanceModelFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

DonationBalanceModel donationBalanceModelFromJson(String str) =>
    DonationBalanceModel.fromJson(Safe.map(json.decode(str)));

String donationBalanceModelToJson(DonationBalanceModel data) =>
    json.encode(data.toJson());

class DonationBalanceModel {
  DonationBalanceModel({
    required this.message,
  });

  Message message;

  factory DonationBalanceModel.fromJson(json) =>
      DonationBalanceModel(
        message: Message.fromJson(Safe.map(json["message"])),
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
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
