
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

Tag tagFromJson(String str) => Tag.fromJson(Safe.map(json.decode(str)));

String tagToJson(Tag data) => json.encode(data.toJson());

class Tag {
  Tag({
    required this.id,
    required this.name,
    required this.inOrder,
  });

  int id;
  String name;
  int? inOrder;

  factory Tag.fromJson(Map<String, dynamic> json) => Tag(
        id: Safe.integer(json["id"]),
        name: Safe.str(json["name"]),
        inOrder: json["in_order"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "in_order": inOrder,
      };
}
