import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/studyMaterial.dart';

class Announcement {
  Announcement({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
  });
  late final int id;
  late final DateTime createdAt;
  late final String title;
  late final String description;
  late final List<StudyMaterial> files;

  Announcement.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    title = Safe.str(json['title'] ?? "");
    createdAt = json['created_at'] == null
        ? DateTime.now()
        : DateTime.parse(json['created_at']);
    description = Safe.str(json['description'] ?? "");
    files = (Safe.list((json['file'] ?? [])))
        .map((file) => StudyMaterial.fromJson(Map.from(Safe.map(file))))
        .toList();
  }
}
