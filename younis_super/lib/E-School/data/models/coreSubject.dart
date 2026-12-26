import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/subject.dart';

class CoreSubject extends Subject {
  late final int classId;

  CoreSubject.fromJson({required Map<String, dynamic> json})
      : super.fromJson(Map.from(Safe.map(json['subject'] ?? {}))) {
    classId = Safe.integer(json['class_id'] ?? 0);
  }
}
