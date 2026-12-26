import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';

class ClubMemberModel {
  int id = 0;
  int clubId = 0;
  int userId = 0;
  int isAdmin = 0;
  User? user;

  ClubMemberModel();

  factory ClubMemberModel.fromJson(dynamic json) {
    ClubMemberModel model = ClubMemberModel();
    model.id = Safe.integer(json['id']);
    model.clubId = Safe.integer(json['club_id']);
    model.userId = Safe.integer(json['user_id']);
    model.isAdmin = Safe.integer(json['is_admin']);
    model.user = User.fromJson(Safe.map(json['user']));

    return model;
  }
}
