import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/subject.dart';

class ResultOnline {
  ResultOnline({
    required this.examId,
    required this.examName,
    required this.examDate,
    required this.subject,
    required this.totalMarks,
    required this.obtainedMarks,
  });

  late final int examId;
  late final String examName;
  late final String examDate;
  late final String totalMarks;
  late final String obtainedMarks;
  late final Subject subject;

  ResultOnline.fromJson(Map<String, dynamic> json) {
    examId = Safe.integer(json['online_exam_id']);
    examName = Safe.str(json['title']);
    examDate = Safe.str(json['exam_submitted_date'] ?? "");
    subject = Subject.fromJson(Safe.map(json['subject']));
    totalMarks = Safe.str(json['total_marks']);
    obtainedMarks = Safe.str(json['obtained_marks']);
  }
}
