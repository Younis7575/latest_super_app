
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

import 'package:fuodz/client/models/user.dart';

ProductReview productReviewFromJson(String str) =>
    ProductReview.fromJson(Safe.map(json.decode(str)));

String productReviewToJson(ProductReview data) => json.encode(data.toJson());

class ProductReview {
  ProductReview({
    required this.id,
    required this.productId,
    required this.orderId,
    required this.userId,
    required this.rating,
    required this.review,
    required this.createdAt,
    required this.updatedAt,
    required this.formattedDate,
    required this.formattedUpdatedDate,
    required this.photo,
    required this.user,
  });

  int id;
  int productId;
  int orderId;
  int userId;
  int rating;
  String review;
  DateTime createdAt;
  DateTime updatedAt;
  String formattedDate;
  String formattedUpdatedDate;
  String photo;
  User user;

  factory ProductReview.fromJson(Map<String, dynamic> json) => ProductReview(
        id: Safe.integer(json["id"]),
        productId: Safe.integer(json["product_id"]),
        orderId: Safe.integer(json["order_id"]),
        userId: Safe.integer(json["user_id"]),
        rating: Safe.integer(json["rating"]),
        review: Safe.str(json["review"]),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
        formattedDate: Safe.str(json["formatted_date"]),
        formattedUpdatedDate: Safe.str(json["formatted_updated_date"]),
        photo: Safe.str(json["photo"]),
        user: User.fromJson(Safe.map(json["user"])),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "product_id": productId,
        "order_id": orderId,
        "user_id": userId,
        "rating": rating,
        "review": review,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "formatted_date": formattedDate,
        "formatted_updated_date": formattedUpdatedDate,
        "photo": photo,
        "user": user.toJson(),
      };
}
