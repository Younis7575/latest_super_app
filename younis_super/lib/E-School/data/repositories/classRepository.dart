import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/electiveSubjectGroup.dart';
import 'package:fuodz/E-School/utils/api.dart';

class ClassRepository {
  Future<List<ElectiveSubjectGroup>> getElectiveSubjects() async {
    try {
      final result = await Api.get(url: Api.classSubjects, useAuthToken: true);

      final electiveSubjectGroups =
          Safe.list(result['data']['elective_subject_group']);

      return electiveSubjectGroups
          .map((json) => ElectiveSubjectGroup.fromJson(json))
          .toList();
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}
