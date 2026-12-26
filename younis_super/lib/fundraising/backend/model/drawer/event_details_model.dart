import 'package:fuodz/utils/safe.dart';
class EventDetailsModel {
  EventDetailsModel({
//  required   this.message,
    required this.data,
  });

  // Message message;
  Data data;

  factory EventDetailsModel.fromJson(json) => EventDetailsModel(
        // message: Message.fromJson(json["message"]),
        data: Data.fromJson(Safe.map(json)),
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
    required this.event,
  });

  String defaultImage;
  String imagePath;
  Event event;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        event: Event.fromJson(Safe.map(json["event"])),
      );

  Map<String, dynamic> toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "event": event.toJson(),
      };
}

class Event {
  Event({
    required this.id,
    required this.slug,
    required this.title,
    required this.details,
    required this.tags,
    required this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  String slug;
  String title;
  String details;
  List<String> tags;
  String image;
  int status;
  DateTime createdAt;
  DateTime updatedAt;

  factory Event.fromJson(json) => Event(
        id: Safe.integer(json["id"]),
        slug: Safe.str(json["slug"]),
        title: Safe.str(json["title"]),
        details: Safe.str(json["details"]),
        tags: [],
        image: Safe.str(json["image"]),
        status: Safe.integer(json["status"]),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "slug": slug,
        "title": title,
        "details": details,
        "tags": [],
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
