// To parse this JSON data, do
//
//

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

DashboardModel dashboardModelFromJson(String str) =>
    DashboardModel.fromJson(Safe.map(json.decode(str)));

String dashboardModelToJson(DashboardModel data) => json.encode(data.toJson());

class DashboardModel {
  Campaigns? campaigns;

  DashboardModel({
    this.campaigns,
  });

  factory DashboardModel.fromJson(json) => DashboardModel(
        campaigns: Campaigns.fromJson(Safe.map(json["campaigns"])),
      );

  toJson() => {
        "campaigns": campaigns!.toJson(),
      };
}

class Campaigns {
  String defaultImage;
  String imagePath;
  List<CampaignsDatum> data;

  Campaigns({
    required this.defaultImage,
    required this.imagePath,
    required this.data,
  });

  factory Campaigns.fromJson(json) => Campaigns(
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        data: List<CampaignsDatum>.from(
            Safe.list(json["data"]).map((x) => CampaignsDatum.fromJson(Safe.map(x)))),
      );

  toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class CampaignsDatum {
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

  CampaignsDatum({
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

  factory CampaignsDatum.fromJson(json) => CampaignsDatum(
        id: Safe.integer(json["id"]),
        // adminId: json["admin_id"],
        slug: Safe.str(json["slug"]),
        title: Safe.str(json["title"]),
        desc: json["desc"].toString(),
        ourGoal: Safe.str(json["our_goal"]),
        raised: Safe.str(json["raised"]),
        toGo: Safe.str(json["to_go"]),
        image: Safe.str(json["image"]),
        status: Safe.integer(json["status"]),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
      );

  toJson() => {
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

class Galleries {
  String defaultImage;
  String imagePath;
  List<GalleriesDatum> data;

  Galleries({
    required this.defaultImage,
    required this.imagePath,
    required this.data,
  });

  factory Galleries.fromJson(Map<String, dynamic> json) => Galleries(
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        data: List<GalleriesDatum>.from(
            Safe.list(json["data"]).map((x) => GalleriesDatum.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class GalleriesDatum {
  String id;
  String title;
  String tag;
  String image;

  GalleriesDatum({
    required this.id,
    required this.title,
    required this.tag,
    required this.image,
  });

  factory GalleriesDatum.fromJson(Map<String, dynamic> json) => GalleriesDatum(
        id: Safe.str(json["id"]),
        title: Safe.str(json["title"]),
        tag: Safe.str(json["tag"]),
        image: Safe.str(json["image"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "tag": tag,
        "image": image,
      };
}

class Testimonials {
  String defaultImage;
  String imagePath;
  List<TestimonialsDatum> data;

  Testimonials({
    required this.defaultImage,
    required this.imagePath,
    required this.data,
  });

  factory Testimonials.fromJson(Map<String, dynamic> json) => Testimonials(
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        data: List<TestimonialsDatum>.from(
            Safe.list(json["data"]).map((x) => TestimonialsDatum.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class TestimonialsDatum {
  String id;
  String name;
  String details;
  String image;

  TestimonialsDatum({
    required this.id,
    required this.name,
    required this.details,
    required this.image,
  });

  factory TestimonialsDatum.fromJson(Map<String, dynamic> json) =>
      TestimonialsDatum(
        id: Safe.str(json["id"]),
        name: Safe.str(json["name"]),
        details: Safe.str(json["details"]),
        image: Safe.str(json["image"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "details": details,
        "image": image,
      };
}

class Message {
  List<String> success;

  Message({
    required this.success,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(Safe.list(json["success"]).map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
