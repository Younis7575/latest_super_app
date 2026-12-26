import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/coreSubject.dart';
import 'package:fuodz/E-School/data/models/electiveSubject.dart';
import 'package:fuodz/E-School/data/models/teacher.dart';
import 'package:fuodz/E-School/utils/api.dart';

class ParentRepository {
  Future<Map<String, dynamic>> fetchChildSubjects({
    required int childId,
  }) async {
    try {
      final result = await Api.get(
        url: Api.subjectsByChildId,
        useAuthToken: true,
        queryParameters: {"child_id": childId},
      );

      final coreSubjects = (Safe.list(result['data']['core_subject']))
          .map((e) => CoreSubject.fromJson(json: Map.from(e)))
          .toList();

      //If class have any elective subjects then of key of elective subject will be there
      //if elective subject key has empty list means student has not slected any
      //elective subjctes

      //If there is not electvie subjects key in result means no elective subjects
      //in given class

      final electiveSubjects =
          (Safe.list((result['data']['elective_subject'] ?? [])))
              .map(
                (e) => ElectiveSubject.fromJson(
                  electiveSubjectGroupId: 0,
                  json: Map.from(Safe.map(e['subject'])),
                ),
              )
              .toList();

      return {
        "coreSubjects": coreSubjects,
        "electiveSubjects": electiveSubjects,
        "doesClassHaveElectiveSubjects":
            result['data']['elective_subject'] != null
      };
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<List<Teacher>> fetchChildTeachers({required int childId}) async {
    try {
      final result = await Api.get(
        url: Api.getStudentTeachersParent,
        useAuthToken: true,
        queryParameters: {"child_id": childId},
      );
      return (Safe.list(result['data']))
          .map((teacher) => Teacher.fromJson(Map.from(teacher)))
          .toList();
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}
