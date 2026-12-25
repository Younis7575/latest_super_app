// // To parse this JSON data, do
// //
// //     final donationInfoModel = donationInfoModelFromJson(jsonString);

// import 'dart:convert';

// DonationInfoModel donationInfoModelFromJson(String str) =>
//     DonationInfoModel.fromJson(json.decode(str));

// String donationInfoModelToJson(DonationInfoModel data) =>
//     json.encode(data.toJson());

// class DonationInfoModel {
//   DonationInfoModel({
//     required this.message,
//     required this.data,
//   });

//   Message message;
//   List<Datum> data;

//   factory DonationInfoModel.fromJson(Map<String, dynamic> json) =>
//       DonationInfoModel(
//         message: Message.fromJson(json["message"]),
//         data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "message": message.toJson(),
//         "data": List<dynamic>.from(data.map((x) => x.toJson())),
//       };
// }

// class Datum {
//   Datum({
//     required this.alias,
//     required this.name,
//     required this.type,
//     this.amount,
//   });

//   String alias;
//   String name;
//   String type;
//   dynamic amount;

//   factory Datum.fromJson(Map<String, dynamic> json) => Datum(
//         alias: json["alias"],
//         name: json["name"],
//         type: json["type"],
//         amount: json["amount"] ?? "",
//       );

//   Map<String, dynamic> toJson() => {
//         "alias": alias,
//         "name": name,
//         "type": type,
//         "amount": amount,
//       };
// }

// class Message {
//   Message({
//     required this.success,
//   });

//   List<String> success;

//   factory Message.fromJson(Map<String, dynamic> json) => Message(
//         success: List<String>.from(json["success"].map((x) => x)),
//       );

//   Map<String, dynamic> toJson() => {
//         "success": List<dynamic>.from(success.map((x) => x)),
//       };
// }
