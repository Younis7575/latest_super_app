// To parse this JSON data, do
//
//     final notificatonListModal = notificatonListModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

NotificatonListModal notificatonListModalFromJson(String str) => NotificatonListModal.fromJson(Safe.map(json.decode(str)));

String notificatonListModalToJson(NotificatonListModal data) => json.encode(data.toJson());

class NotificatonListModal {
  List<NotificationDatum> notificationData;
  String responseCode;
  String result;
  String responseMsg;

  NotificatonListModal({
    required this.notificationData,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory NotificatonListModal.fromJson(Map<String, dynamic> json) => NotificatonListModal(
    notificationData: List<NotificationDatum>.from(Safe.list(json["NotificationData"]).map((x) => NotificationDatum.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "NotificationData": List<dynamic>.from(notificationData.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class NotificationDatum {
  String id;
  String uid;
  DateTime datetime;
  String title;
  String description;

  NotificationDatum({
    required this.id,
    required this.uid,
    required this.datetime,
    required this.title,
    required this.description,
  });

  factory NotificationDatum.fromJson(Map<String, dynamic> json) => NotificationDatum(
    id: Safe.str(json["id"]),
    uid: Safe.str(json["uid"]),
    datetime: Safe.date(Safe.str(json["datetime"])),
    title: Safe.str(json["title"]),
    description: Safe.str(json["description"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "uid": uid,
    "datetime": datetime.toIso8601String(),
    "title": title,
    "description": description,
  };
}
