import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/electiveSubject.dart';

class ElectiveSubjectGroup {
  late final int id;
  late final int totalSelectableSubjects;
  late final int totalSubjects;
  late final List<ElectiveSubject> subjects;

  ElectiveSubjectGroup({
    required this.id,
    required this.totalSelectableSubjects,
    required this.subjects,
    required this.totalSubjects,
  });

  ElectiveSubjectGroup.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    totalSelectableSubjects = Safe.integer(json['total_selectable_subjects'] ?? 0);
    totalSubjects = Safe.integer(json['total_subjects'] ?? 0);
    subjects = json['elective_subjects'] == null
        ? <ElectiveSubject>[]
        : (json['elective_subjects'] as List)
            .map(
              (electiveSubject) => ElectiveSubject.fromJson(
                electiveSubjectGroupId: id,
                json: Map.from(Safe.map(electiveSubject['subject'])),
              ),
            )
            .toList();
  }
}
