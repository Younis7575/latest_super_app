import 'package:fuodz/utils/safe.dart';
class ZoomMeeting {
  final String id;
  final String joinUrl;
  final String startUrl;
  final String topic;
  final DateTime startTime;

  ZoomMeeting({
    required this.id,
    required this.joinUrl,
    required this.startUrl,
    required this.topic,
    required this.startTime,
  });

  factory ZoomMeeting.fromJson(Map<String, dynamic> json) {
    return ZoomMeeting(
      id: Safe.str(json['id']),
      joinUrl: Safe.str(json['join_url']),
      startUrl: Safe.str(json['start_url']),
      topic: Safe.str(json['topic']),
      startTime: Safe.date(Safe.str(json['start_time'])),
    );
  }
}