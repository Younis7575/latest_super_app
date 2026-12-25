import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/parent.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

abstract class StudentParentDetailsState extends Equatable {}

class StudentParentDetailsInitial extends StudentParentDetailsState {
  @override
  List<Object?> get props => [];
}

class StudentParentDetailsFetchInProgress extends StudentParentDetailsState {
  @override
  List<Object?> get props => [];
}

class StudentParentDetailsFetchSuccess extends StudentParentDetailsState {
  final Parent mother;
  final Parent father;
  final Parent guardian;

  StudentParentDetailsFetchSuccess({
    required this.father,
    required this.guardian,
    required this.mother,
  });

  @override
  List<Object?> get props => [mother, father, guardian];
}

class StudentParentDetailsFetchFailure extends StudentParentDetailsState {
  final String errorMessage;

  StudentParentDetailsFetchFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class StudentParentDetailsController extends GetxController {
  final StudentRepository _studentRepository;

  final state = Rx<StudentParentDetailsState>(StudentParentDetailsInitial());

  StudentParentDetailsController(this._studentRepository);

  Future<void> getStudentParentDetails() async {
    state.value = StudentParentDetailsFetchInProgress();
    try {
      final result = await _studentRepository.fetchParentDetails();
      state.value = StudentParentDetailsFetchSuccess(
        father: result['father'],
        guardian: result['guardian'],
        mother: result['mother'],
      );
    } catch (e) {
      state.value = StudentParentDetailsFetchFailure(e.toString());
    }
  }
}
