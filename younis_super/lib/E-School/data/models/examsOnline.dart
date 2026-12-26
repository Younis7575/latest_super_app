import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/subject.dart';

class ExamsOnline {
  ExamsOnline({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.examKey,
    required this.duration,
    required this.totalMarks,
    required this.subject,
  });
  late final int id;
  late final String title;
  late final String startDate;
  late final String endDate;
  late final int examKey;
  late final int duration;
  late final String totalMarks;
  late final Subject subject;

  ExamsOnline.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['exam_id']);
    title = Safe.str(json['title']);
    examKey = Safe.integer(json['exam_key']);
    duration = Safe.integer(json['duration']);
    startDate = Safe.str(json['start_date']);
    endDate = Safe.str(json['end_date']);
    totalMarks = Safe.str(json['total_marks']);
    subject = Subject.fromJson(Safe.map(json['subject']));
  }
}
