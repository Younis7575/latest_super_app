import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';

class FollowRequestModel {
  int id;

  User sender;

  FollowRequestModel({
    required this.id,
    required this.sender,
    // required this.subCategories,
  });

  factory FollowRequestModel.fromJson(Map<String, dynamic> json) =>
      FollowRequestModel(
        id: Safe.integer(json["id"]),
        sender: User.fromJson(Safe.map(json["followerUserDetail"])),
      );
}
