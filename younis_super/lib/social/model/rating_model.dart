import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/social/helper/date_extension.dart';

class RatingModel {
  int? id;
  int? bookingId;
  User? user;
  double rating;
  String reviewMsg;
  int? createdAt;

  RatingModel({
    this.id,
    this.bookingId,
    this.user,
    required this.rating,
    required this.reviewMsg,
    this.createdAt,
  });

  factory RatingModel.fromJson(Map<dynamic, dynamic> json) => RatingModel(
        id: json["id"],
        user: User.fromJson(Safe.map(json["user"])),
        rating: Safe.dbl(json["rating"].toString()),
        reviewMsg: Safe.str(json["review"]),
        createdAt: json["created_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": bookingId,
        "feedback": reviewMsg,
        "rating": rating,
      };

  String get timeAgoStr {
    var date = DateTime.fromMillisecondsSinceEpoch(createdAt! * 1000);
    return (date.getTimeAgo); // 15 minutes ago
  }
}
