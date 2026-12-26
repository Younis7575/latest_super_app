import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/model/club_model.dart';

class ClubInvitation {
  int? id;
  ClubModel? club;

  ClubInvitation();

  factory ClubInvitation.fromJson(dynamic json) {
    ClubInvitation model = ClubInvitation();
    model.id = json['id'];
    model.club = ClubModel.fromJson(Safe.map(json['club']));

    return model;
  }
}
