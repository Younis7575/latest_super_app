// To parse this JSON data, do
//
//     final donationBalanceModel = donationBalanceModelFromJson(jsonString);

import 'dart:convert';

DonationBalanceModel donationBalanceModelFromJson(String str) =>
    DonationBalanceModel.fromJson(json.decode(str));

String donationBalanceModelToJson(DonationBalanceModel data) =>
    json.encode(data.toJson());

class DonationBalanceModel {
  DonationBalanceModel({
    required this.message,
  });

  Message message;

  factory DonationBalanceModel.fromJson(json) =>
      DonationBalanceModel(
        message: Message.fromJson(json["message"]),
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
        success: List<String>.from(json["success"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
