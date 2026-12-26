import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

PaymentMethod paymentMethodFromJson(String str) =>
    PaymentMethod.fromJson(Safe.map(json.decode(str)));

String paymentMethodToJson(PaymentMethod data) => json.encode(data.toJson());

class PaymentMethod {
  PaymentMethod({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    required this.isCash,
    required this.createdAt,
    required this.updatedAt,
    required this.formattedDate,
    required this.photo,
  });

  int id;
  String name;
  String slug;
  int isActive;
  int isCash;
  DateTime createdAt;
  DateTime updatedAt;
  String formattedDate;
  String photo;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
        id: Safe.integer(json["id"]),
        name: Safe.str(json["name"]),
        slug: Safe.str(json["slug"]),
        isActive: Safe.integer(json["is_active"].toString()),
        isCash: Safe.integer(json["is_cash"].toString()),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
        formattedDate: Safe.str(json["formatted_date"]),
        photo: Safe.str(json["photo"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "slug": slug,
        "is_active": isActive,
        "is_cash": isCash,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "formatted_date": formattedDate,
        "photo": photo,
      };
}
