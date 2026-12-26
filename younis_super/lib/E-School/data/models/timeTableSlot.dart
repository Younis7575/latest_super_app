import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/subject.dart';

class TimeTableSlot {
  TimeTableSlot({
    required this.startTime,
    required this.endTime,
    required this.day,
    required this.dayName,
    required this.subject,
    required this.teacherFirstName,
    required this.teacherLastName,
  });
  late final String startTime;
  late final String endTime;
  late final int day;
  late final String dayName;
  late final Subject subject;
  late final String teacherFirstName;
  late final String teacherLastName;

  TimeTableSlot.fromJson(Map<String, dynamic> json) {
    startTime = Safe.str(json['start_time'] ?? "");
    teacherLastName = Safe.str(json['teacher_last_name'] ?? "");
    endTime = Safe.str(json['end_time'] ?? "");
    day = Safe.integer(json['day'] ?? 0);
    dayName = Safe.str(json['day_name'] ?? "");
    subject = Subject.fromJson(Map.from(Safe.map(json['subject'] ?? {})));
    teacherFirstName = Safe.str(json['teacher_first_name'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['start_time'] = startTime;
    _data['end_time'] = endTime;
    _data['day'] = day;
    _data['day_name'] = dayName;
    _data['subject'] = subject.toJson();
    _data['teacher_first_name'] = teacherFirstName;
    _data['teacher_last_name'] = teacherLastName;
    return _data;
  }
}
