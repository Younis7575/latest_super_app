// To parse this JSON data, do
//
//     final eventsModel = eventsModelFromJson(jsonString);

import 'dart:convert';

EventsModel eventsModelFromJson(String str, id) =>
    EventsModel.fromJson(json.decode(str), id);

String eventsModelToJson(EventsModel data) => json.encode(data.toJson());

class EventsModel {
  EventsModel({
    required this.message,
    required this.data,
  });

  Message message;
  Data data;

  factory EventsModel.fromJson(json, id) => EventsModel(
        message: Message.fromJson(json),
        data: Data.fromJson(json["data"], id),
      );

  toJson() => {
        "message": message.toJson(),
        "data": data.toJson(),
      };
}

class Data {
  Data({
    required this.events,
    required this.recentEvents,
    required this.categories,
  });

  Events events;
  Events recentEvents;
  List<Category> categories;

  factory Data.fromJson(json, id) => Data(
        events: Events.fromJson(json["events"], id),
        recentEvents: Events.fromJson(json["recent_events"], id),
        categories: List<Category>.from(
            json["categories"].map((x) => Category.fromJson(x))),
      );

  toJson() => {
        "events": events.toJson(),
        "recent_events": recentEvents.toJson(),
        "categories": List<dynamic>.from(categories.map((x) => x.toJson())),
      };
}

class Category {
  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  String name;
  String slug;
  dynamic type;
  dynamic status;
  DateTime createdAt;
  DateTime updatedAt;

  factory Category.fromJson(json) => Category(
        id: json["id"],
        name: json["name"],
        slug: json["slug"],
        type: json["type"],
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  toJson() => {
        "id": id,
        "name": name,
        "slug": slug,
        "type": type,
        "status": status,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}

class Events {
  Events({
    required this.defaultImage,
    required this.imagePath,
    required this.events,
  });

  String defaultImage;
  String imagePath;
  List<Event> events;

  factory Events.fromJson(json, id) => Events(
        defaultImage: json["default_image"],
        imagePath: json["image_path"],
        events: id == '' || id == '0'
            ? List<Event>.from(json["events"].map((x) => Event.fromJson(x)))
            : List<Event>.from(json["events"].map((x) => Event.fromJson(x)))
                .where((element) => element.categoryId == int.parse(id))
                .toList(),
      );

  toJson() => {
        "default_image": defaultImage,
        "image_path": imagePath,
        "events": List<dynamic>.from(events.map((x) => x.toJson())),
      };
}

class Event {
  Event({
    required this.id,
    required this.categoryId,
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
  int categoryId;
  String slug;
  String title;
  String details;
  List<String> tags;
  String image;
  dynamic status;
  DateTime createdAt;
  DateTime updatedAt;

  factory Event.fromJson(json) => Event(
        id: json["id"],
        // categoryId: int.parse(json["category_id"]),
        categoryId: json["category_id"] is int
            ? json["category_id"]
            : int.parse(json["category_id"]),
        slug: json["slug"],
        title: json["title"],
        details: json["details"],
        tags: [],
        image: json["image"],
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  toJson() => {
        "id": id,
        "category_id": categoryId,
        "slug": slug,
        "title": title,
        "details": details,
        "tags": List<dynamic>.from(tags.map((x) => x)),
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

  factory Message.fromJson(json) => Message(
        success: List<String>.from(json["success"].map((x) => x)),
      );

  toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
