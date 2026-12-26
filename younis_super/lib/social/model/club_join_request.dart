import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';

class ClubJoinRequest {
  int? id;
  User? user;

  ClubJoinRequest();

  factory ClubJoinRequest.fromJson(dynamic json) {
    ClubJoinRequest model = ClubJoinRequest();
    model.id = json['id'];
    model.user = User.fromJson(Safe.map(json['user']));

    return model;
  }
}
