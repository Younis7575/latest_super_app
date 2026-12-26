import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/data/repositories/parentRepository.dart';
import 'package:get/get.dart';

class ChildSubjectsState {
  const ChildSubjectsState();
}

class ChildSubjectsInitial extends ChildSubjectsState {}

class ChildSubjectsFetchInProgress extends ChildSubjectsState {}

class ChildSubjectsFetchSuccess extends ChildSubjectsState {
  final List<Subject> electiveSubjects;
  final List<Subject> coreSubjects;
  final bool doesClassHaveElectiveSubjects;

  ChildSubjectsFetchSuccess({
    required this.coreSubjects,
    required this.electiveSubjects,
    required this.doesClassHaveElectiveSubjects,
  });
}

class ChildSubjectsFetchFailure extends ChildSubjectsState {
  final String errorMessage;

  ChildSubjectsFetchFailure(this.errorMessage);
}

class ChildSubjectsController extends GetxController {
  final ParentRepository _parentRepository;

  final state = Rx<ChildSubjectsState>(ChildSubjectsInitial());

  ChildSubjectsController(this._parentRepository);

  get student => null;

  Future<void> fetchChildSubjects(int childId) async {
    state.value = ChildSubjectsFetchInProgress();

    try {
      final result = await _parentRepository.fetchChildSubjects(childId: childId);
      state.value = ChildSubjectsFetchSuccess(
        coreSubjects: Safe.listOf<Subject>(result['coreSubjects']),
        electiveSubjects: Safe.listOf<Subject>(result['electiveSubjects']),
        doesClassHaveElectiveSubjects: result['doesClassHaveElectiveSubjects'],
      );
    } catch (e) {
      state.value = ChildSubjectsFetchFailure(e.toString());
    }
  }

  List<Subject> getSubjects() {
    if (state.value is ChildSubjectsFetchSuccess) {
      List<Subject> subjects = [];
      
      subjects.addAll(
        (state.value as ChildSubjectsFetchSuccess)
            .coreSubjects
            .where((element) => element.id != 0)
            .toList(),
      );

      subjects.addAll(
        (state.value as ChildSubjectsFetchSuccess)
            .electiveSubjects
            .where((element) => element.id != 0)
            .toList(),
      );

      return subjects;
    }

    return [];
  }

  List<Subject> getSubjectsForAssignmentContainer() {
    return getSubjects()
      ..insert(
        0,
        Subject(
          bgColor: "",
          id: 0,
          code: "",
          image: "",
          mediumId: 1,
          name: "",
          type: "",
        ),
      );
  }
}
