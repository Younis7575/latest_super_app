import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

abstract class SelectElectiveSubjectsState extends Equatable {}

class SelectElectiveSubjectsInitial extends SelectElectiveSubjectsState {
  @override
  List<Object?> get props => [];
}

class SelectElectiveSubjectsInProgress extends SelectElectiveSubjectsState {
  @override
  List<Object?> get props => [];
}

class SelectElectiveSubjectsSuccess extends SelectElectiveSubjectsState {
  final List<int> electedSubjectIds;

  SelectElectiveSubjectsSuccess(this.electedSubjectIds);

  @override
  List<Object?> get props => [electedSubjectIds];
}

class SelectElectiveSubjectsFailure extends SelectElectiveSubjectsState {
  final String errorMessage;

  SelectElectiveSubjectsFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class SelectElectiveSubjectsController extends GetxController {
  final StudentRepository _studentRepository;

  final state = Rx<SelectElectiveSubjectsState>(SelectElectiveSubjectsInitial());

  SelectElectiveSubjectsController(this._studentRepository);

  List<int> _getElectedSubjectIds(Map<int, List<int>> electedSubjectGroups) {
    List<int> subjectIds = [];

    for (var key in electedSubjectGroups.keys) {
      subjectIds.addAll(electedSubjectGroups[key]!.toList());
    }

    return subjectIds;
  }

  void selectElectiveSubjects({
    required Map<int, List<int>> electedSubjectGroups,
  }) {
    state.value = SelectElectiveSubjectsInProgress();
    
    _studentRepository
        .selectElectiveSubjects(electedSubjectGroups: electedSubjectGroups)
        .then((value) {
          state.value = SelectElectiveSubjectsSuccess(
            _getElectedSubjectIds(electedSubjectGroups),
          );
        })
        .catchError((e) {
          state.value = SelectElectiveSubjectsFailure(e.toString());
        });
  }
}
