import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/social/helper/date_extension.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:intl/intl.dart';

class CallHistoryModel {
  int id;
  int status;
  int callerId;
  int startTime;
  int endTime;
  int callTime;
  int callType;
  User callerDetail;
  User receiverDetail;

  CallHistoryModel({
    required this.id,
    required this.status,
    required this.startTime,
    required this.callerId,
    required this.endTime,
    required this.callTime,
    required this.callType,
    required this.callerDetail,
    required this.receiverDetail,
  });

  factory CallHistoryModel.fromJson(dynamic json) => CallHistoryModel(
        id: Safe.integer(json['id']),
        status: Safe.integer(json['status']),
        startTime: Safe.integer(json['start_time']),
        endTime: Safe.integer(json['end_time'] ?? 0),
        callTime: Safe.integer(json['total_time'] ?? 0),
        callerId: Safe.integer(json['caller_id']),
        callType: Safe.integer(json['call_type']),
        callerDetail: User.fromJson(Safe.map(json['callerDetail'])),
        receiverDetail: User.fromJson(Safe.map(json['receiverDetail'])),
      );

  User get opponent {
    if (callerDetail.id == AuthServices.currentUser!.id) {
      return receiverDetail;
    }
    return callerDetail;
  }

  bool get isMissedCall {
    return isOutgoing == false && (status == 1 || status == 2 || status == 3);
  }

  bool get isOutgoing {
    return callerDetail.id == AuthServices.currentUser!.id;
  }

  String get timeOfCall {
    DateTime callStartTime =
        DateTime.fromMillisecondsSinceEpoch(startTime * 1000);

    if (DateTime.now().isSameDate(callStartTime)) {
      String formattedTime = DateFormat('hh:mm a').format(callStartTime);
      return formattedTime;
    }

    int callStartDay = int.parse(DateFormat('d').format(callStartTime));
    int today = int.parse(DateFormat('d').format(DateTime.now()));

    if (callStartDay - today == 1 || callStartDay - today == -1) {
      return yesterdayString.tr;
    } else if (DateTime.now().difference(callStartTime).inDays < 7) {
      return DateFormat('EEEE').format(callStartTime);
    }

    return DateFormat('dd-MM-yyyy').format(callStartTime);
  }

  String get duration {
    int min = callTime ~/ 60;
    int sec = callTime % 60;

    String parsedTime =
        "${getParsedTime(min.toString())}:${getParsedTime(sec.toString())}";

    return parsedTime;
  }

  String getParsedTime(String time) {
    if (time.length <= 1) return "0$time";
    return time;
  }
}
