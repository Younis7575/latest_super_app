import 'package:fuodz/utils/safe.dart';
class AttendanceDay {
  AttendanceDay({
    required this.id,
    required this.studentId,
    required this.sessionYearId,
    required this.type,
    required this.date,
    required this.remark,
  });
  late final int id;
  late final int studentId;
  late final int sessionYearId;
  late final int type;
  late final DateTime date;
  late final String remark;

  AttendanceDay.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    studentId = Safe.integer(json['student_id'] ?? 0);
    sessionYearId = Safe.integer(json['session_year_id'] ?? 0);
    type = Safe.integer(json['type'] ?? -1);
    date = json['date'] == null ? DateTime.now() : DateTime.parse(json['date']);
    remark = Safe.str(json['remark'] ?? "");
  }
}
