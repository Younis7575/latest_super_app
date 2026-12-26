import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';

class LiveCallHostUser {
  User userDetail;
  bool isMainHost;
  int totalCoins;
  int totalGifts;

  LiveCallHostUser(
      {required this.userDetail,
      required this.isMainHost,
      required this.totalCoins,
      required this.totalGifts});

  factory LiveCallHostUser.fromJson(dynamic json) {
    LiveCallHostUser model = LiveCallHostUser(
        userDetail: User.fromJson(Safe.map(json['user'])),
        isMainHost: json['isSuperHost'] == 1,
        totalCoins: Safe.integer(json['totalCoin'] ?? 0),
        totalGifts: Safe.integer(json['totalGift'] ?? 0));

    return model;
  }
}

class UserLiveCallDetail {
  int id = 0;
  int startTime = 0;
  int? endTime;
  int? totalTime;
  int status = 0;
  String token = '';
  String channelName = '';
  List<User>? host;

  UserLiveCallDetail();

  factory UserLiveCallDetail.fromJson(dynamic json) {
    UserLiveCallDetail model = UserLiveCallDetail();

    model.id = Safe.integer(json['id']);
    model.status = Safe.integer(json['status']);
    model.startTime = Safe.integer(json['start_time']);
    model.endTime = json['end_time'];
    model.totalTime = json['total_time'];
    model.token = Safe.str(json['token'] ?? '');
    model.channelName = Safe.str(json['channel_name'] ?? '');

    if (json['userdetails'] != null) {
      model.host = <User>[];
      json['userdetails'].forEach((v) {
        model.host!.add(User.fromJson(Safe.map(v)));
      });
    }
    return model;
  }
}

class GiftSummary {
  int totalGift = 0;
  int totalCoin = 0;

  GiftSummary();

  factory GiftSummary.fromJson(dynamic json) {
    GiftSummary model = GiftSummary();
    model.totalGift = Safe.integer(json['totalGift']);
    model.totalCoin = Safe.integer(json['totalCoin']);
    return model;
  }
}

class InterestModel {
  int id = 0;
  String name = "";

  InterestModel();

  factory InterestModel.fromJson(dynamic json) {
    InterestModel model = InterestModel();
    model.id = Safe.integer(json['id'] ?? json['interest_id']);
    model.name = Safe.str(json['name']);
    return model;
  }
}

class LanguageModel {
  int? id;
  String? name;

  LanguageModel({
    required this.id,
    required this.name,
  });

  factory LanguageModel.fromJson(Map<String, dynamic> json) => LanguageModel(
        id: json["id"] ?? json["language_id"],
        name: json["name"],
      );
}

class UserSetting {
  int? id;
  int? userId;
  int? relationSetting;

  UserSetting({this.id, this.userId, this.relationSetting});

  UserSetting.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    relationSetting = json['relation_setting'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['relation_setting'] = relationSetting;
    return data;
  }
}
