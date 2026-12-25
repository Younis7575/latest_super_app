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
      id: json['id'],
      joinUrl: json['join_url'],
      startUrl: json['start_url'],
      topic: json['topic'],
      startTime: DateTime.parse(json['start_time']),
    );
  }
}