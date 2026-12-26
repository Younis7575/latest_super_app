import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/studyMaterial.dart';

class Topic {
  Topic({
    required this.id,
    required this.name,
    required this.lessonId,
    required this.description,
  });
  late final int id;
  late final String description;
  late final String name;
  late final int lessonId;
  late final List<StudyMaterial> studyMaterials;

  Topic.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    name = Safe.str(json['name'] ?? "");
    lessonId = Safe.integer(json['lesson_id'] ?? 0);
    description = Safe.str(json['description'] ?? "");

    studyMaterials = (Safe.list((json['file'] ?? [])))
        .map((file) => StudyMaterial.fromJson(Map.from(Safe.map(file))))
        .toList();
  }
}
