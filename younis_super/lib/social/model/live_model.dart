import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:fuodz/social/model/user_model.dart';
import 'package:intl/intl.dart';

class LiveModel {
  int id = 0;
  int startTime = 0;
  int endTime = 0;
  int totalTime = 0;
  bool isBattle = false;
  GiftSummary? giftSummary;
  String? startedAt;

  LiveModel();

  factory LiveModel.fromJson(dynamic json) {
    LiveModel model = LiveModel();
    model.id = Safe.integer(json['id']);
    model.startTime = Safe.integer(json['start_time']);
    model.endTime = Safe.integer(json['end_time']);
    model.totalTime = Safe.integer(json['total_time']);
    model.giftSummary = json['giftSummary'] == null
        ? null
        : GiftSummary.fromJson(json['giftSummary']);

    model.startedAt = DateFormat('dd-MM-yyyy hh:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(Safe.integer(Safe.integer(json['start_time']) * 1000)));

    return model;
  }
}
