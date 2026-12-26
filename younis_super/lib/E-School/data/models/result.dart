import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/subjectMark.dart';

class Result {
  Result({
    required this.resultId,
    required this.examId,
    required this.examName,
    required this.description,
    required this.examDate,
    required this.sessionYear,
    required this.grade,
    required this.obtainedMark,
    required this.percentage,
    required this.subjectMarks,
    required this.totalMark,
  });

  bool get isPassed {
    try {
      return !subjectMarks
          .any((element) => element.obtainedMarks < element.passingMarks);
    } catch (_) {
      return true;
    }
  }

  late final int resultId;
  late final int examId;
  late final List<SubjectMark> subjectMarks;
  late final String examName;
  late final String description;
  late final String examDate;
  late final int totalMark;
  late final int obtainedMark;
  late final double percentage;
  late final String grade;
  late final String sessionYear;

  Result.fromJson(Map<String, dynamic> json) {
    resultId = Safe.integer(json['result']?['result_id'] ?? 0);
    examName = Safe.str(json['result']?['exam_name'] ?? "");
    subjectMarks = (Safe.list((json['exam_marks'] ?? [])))
        .map((subjectMark) => SubjectMark.fromJson(Map.from(Safe.map(subjectMark))))
        .toList();
    description = Safe.str(json['result']?['description'] ?? "");
    examDate = Safe.str(json['result']?['exam_date'] ?? "");
    sessionYear = Safe.str(json['result']?['session_year'] ?? 0);
    totalMark = Safe.integer(json['result']?['total_marks'] ?? 0);
    obtainedMark = Safe.integer(json['result']?['obtained_marks'] ?? 0);
    percentage = Safe.dbl((json['result']?['percentage'] ?? 0).toString());
    grade = Safe.str(json['result']?['grade'] ?? "");
  }
}
