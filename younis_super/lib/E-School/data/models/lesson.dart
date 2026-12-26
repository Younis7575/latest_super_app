import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/studyMaterial.dart';
import 'package:fuodz/E-School/data/models/topic.dart';

class Lesson {
  Lesson({
    required this.id,
    required this.name,
    required this.description,
    required this.classSectionId,
    required this.subjectId,
    required this.studyMaterials,
    required this.topics,
  });
  late final int id;
  late final List<StudyMaterial> studyMaterials;
  late final List<Topic> topics;
  late final String name;
  late final String description;
  late final int classSectionId;
  late final int subjectId;

  Lesson.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    name = Safe.str(json['name'] ?? "");
    topics = (Safe.list((json['topic'] ?? [])))
        .map((topic) => Topic.fromJson(Safe.map(topic)))
        .toList();

    description = Safe.str(json['description'] ?? "");
    classSectionId = Safe.integer(json['class_section_id'] ?? 0);
    subjectId = Safe.integer(json['subject_id'] ?? 0);
    studyMaterials = (Safe.list((json['file'] ?? [])))
        .map((file) => StudyMaterial.fromJson(Map.from(Safe.map(file))))
        .toList();
  }
}
