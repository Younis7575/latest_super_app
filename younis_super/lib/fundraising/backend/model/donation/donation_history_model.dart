import 'package:fuodz/utils/safe.dart';
class DonationHistoryModel {
  DonationHistoryModel({
    required this.data,
  });

  Data data;

  factory DonationHistoryModel.fromJson(json) => DonationHistoryModel(
        data: Data.fromJson(Safe.map(json["data"])),
      );

  Map<String, dynamic> toJson() => {
        "data": data.toJson(),
      };
}

class Data {
  Data({
    required this.defaultImage,
    required this.imagePath,
    required this.donationHistories,
  });

  String defaultImage;
  String imagePath;
  List<DonationHistory> donationHistories;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        donationHistories: List<DonationHistory>.from(
            Safe.list(json["donation_histories"]).map((x) => DonationHistory.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "donation_histories":
            List<dynamic>.from(donationHistories.map((x) => x.toJson())),
      };
}

class DonationHistory {
  DonationHistory({
    required this.image,
    required this.title,
    required this.desc,
    required this.currency,
    required this.amount,
    required this.createdAt,
  });

  String image;
  String title;
  String desc;
  String currency;
  String amount;
  DateTime createdAt;

  factory DonationHistory.fromJson(Map<String, dynamic> json) =>
      DonationHistory(
        image: Safe.str(json["image"]),
        title: Safe.str(json["title"]),
        desc: Safe.str(json["desc"]),
        currency: '\$',
        amount: Safe.str(json["amount"]),
        createdAt: Safe.date(Safe.str(json["created_at"])),
      );

  Map<String, dynamic> toJson() => {
        "image": image,
        "title": title,
        "desc": desc,
        "currency": currency,
        "amount": amount,
        "created_at": createdAt.toIso8601String(),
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
