import 'package:fuodz/utils/safe.dart';
class CampaignModel {
  CampaignModel({
    // required this.message,
    required this.data,
  });

  // Message message;
  Data data;

  factory CampaignModel.fromJson(Map<String, dynamic> json) => CampaignModel(
        // message: Message.fromJson(json["message"]),
        data: Data.fromJson(Safe.map(json["data"])),
      );

  Map<String, dynamic> toJson() => {
        // "message": message.toJson(),
        "data": data.toJson(),
      };
}

class Data {
  Data({
    required this.defaultImage,
    required this.imagePath,
    required this.campaigns,
  });

  String defaultImage;
  String imagePath;
  List<Campaign> campaigns;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        campaigns: List<Campaign>.from(
            Safe.list(json["campaigns"]).map((x) => Campaign.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "campaigns": List<dynamic>.from(campaigns.map((x) => x.toJson())),
      };
}

class Campaign {
  Campaign({
    required this.id,
    // required this.adminId,
    required this.slug,
    required this.title,
    required this.desc,
    required this.ourGoal,
    required this.raised,
    required this.toGo,
    required this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  // int adminId;
  String slug;
  String title;
  String desc;
  String ourGoal;
  String raised;
  String toGo;
  String image;
  int status;
  DateTime createdAt;
  DateTime updatedAt;

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
        id: Safe.integer(json["id"]),
        // adminId: json["admin_id"],
        slug: Safe.str(json["slug"]),
        title: Safe.str(json["title"]),
        desc: Safe.str(json["desc"]),
        ourGoal: Safe.str(json["our_goal"]),
        raised: Safe.str(json["raised"]),
        toGo: Safe.str(json["to_go"]),
        image: Safe.str(json["image"]),
        status: Safe.integer(json["status"]),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        // "admin_id": adminId,
        "slug": slug,
        "title": title,
        "desc": desc,
        "our_goal": ourGoal,
        "raised": raised,
        "to_go": toGo,
        "image": image,
        "status": status,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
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
