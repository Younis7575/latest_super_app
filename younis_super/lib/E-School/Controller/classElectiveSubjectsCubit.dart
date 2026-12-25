import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/electiveSubjectGroup.dart';
import 'package:fuodz/E-School/data/repositories/classRepository.dart';

class ClassElectiveSubjectsState {
  // Base class for states
}

class ClassElectiveSubjectsInitial extends ClassElectiveSubjectsState {}

class ClassElectiveSubjectsFetchInProgress extends ClassElectiveSubjectsState {}

class ClassElectiveSubjectsFetchSuccess extends ClassElectiveSubjectsState {
  final List<ElectiveSubjectGroup> electiveSubjectGroups;

  ClassElectiveSubjectsFetchSuccess({required this.electiveSubjectGroups});
}

class ClassElectiveSubjectsFetchFailure extends ClassElectiveSubjectsState {
  final String errorMessage;

  ClassElectiveSubjectsFetchFailure(this.errorMessage);
}

class ClassElectiveSubjectsController extends GetxController {
  final ClassRepository _classRepository;

  final state = Rx<ClassElectiveSubjectsState>(ClassElectiveSubjectsInitial());

  ClassElectiveSubjectsController(this._classRepository);

  void fetchElectiveSubjects() {
    state.value = ClassElectiveSubjectsFetchInProgress();
    _classRepository.getElectiveSubjects().then((result) {
      state.value = ClassElectiveSubjectsFetchSuccess(electiveSubjectGroups: result);
    }).catchError((e) {
      state.value = ClassElectiveSubjectsFetchFailure(e.toString());
    });
  }

  List<ElectiveSubjectGroup> getElectiveSubjectGroups() {
    if (state.value is ClassElectiveSubjectsFetchSuccess) {
      return (state.value as ClassElectiveSubjectsFetchSuccess).electiveSubjectGroups;
    }
    return [];
  }
}
