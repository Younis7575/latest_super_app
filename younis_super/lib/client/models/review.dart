
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/client/models/vendor.dart';

Review reviewFromJson(String str) => Review.fromJson(Safe.map(json.decode(str)));

String reviewToJson(Review data) => json.encode(data.toJson());

class Review {
  Review({
    required this.id,
    required this.rating,
    required this.review,
    required this.userId,
    required this.vendorId,
    required this.driverId,
    required this.orderId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.formattedDate,
    required this.formattedUpdatedDate,
    required this.photo,
    required this.vendor,
    required this.user,
  });

  int id;
  int rating;
  String review;
  int? userId;
  int? vendorId;
  int? driverId;
  int? orderId;
  DateTime createdAt;
  DateTime updatedAt;
  dynamic deletedAt;
  String formattedDate;
  String formattedUpdatedDate;
  String photo;
  Vendor vendor;
  User user;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: Safe.integer(json["id"]),
        rating: Safe.integer(json["rating"]),
        review: Safe.str(json["review"] == null ? '' : json["review"]),
        userId: json["user_id"],
        vendorId: json["vendor_id"],
        driverId: json["driver_id"],
        orderId: json["order_id"],
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
        deletedAt: json["deleted_at"],
        formattedDate: Safe.str(json["formatted_date"]),
        formattedUpdatedDate: Safe.str(json["formatted_updated_date"]),
        photo: Safe.str(json["photo"]),
        vendor: Vendor.fromJson(Safe.map(json["vendor"])),
        user: User.fromJson(Safe.map(json["user"])),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "rating": rating,
        "review": review,
        "user_id": userId,
        "vendor_id": vendorId,
        "driver_id": driverId,
        "order_id": orderId,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "deleted_at": deletedAt,
        "formatted_date": formattedDate,
        "formatted_updated_date": formattedUpdatedDate,
        "photo": photo,
        "vendor": vendor.toJson(),
        "user": user.toJson(),
      };
}
