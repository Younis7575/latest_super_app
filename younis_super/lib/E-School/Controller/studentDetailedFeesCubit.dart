import 'package:fuodz/E-School/data/models/fees.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

abstract class StudentDetailedFeesState {}

class StudentDetailedFeesInitial extends StudentDetailedFeesState {}

class StudentDetailedFeesFetchSuccess extends StudentDetailedFeesState {
  final ChildFees childFees;

  StudentDetailedFeesFetchSuccess({required this.childFees});
}

class StudentDetailedFeesFetchFailure extends StudentDetailedFeesState {
  final String errorMessage;

  StudentDetailedFeesFetchFailure(this.errorMessage);
}

class StudentDetailedFeesFetchInProgress extends StudentDetailedFeesState {}

class StudentDetailedFeesController extends GetxController {
  final StudentRepository _studentRepository;

  final state = Rx<StudentDetailedFeesState>(StudentDetailedFeesInitial());

  StudentDetailedFeesController(this._studentRepository);

  void fetchDetailedFees({int? classSectionId, int? childId}) {
    state.value = StudentDetailedFeesFetchInProgress();
    _studentRepository
        .fetchDetailedFees(childId: childId ?? 0)
        .then(
          (value) => state.value = StudentDetailedFeesFetchSuccess(childFees: value),
        )
        .catchError((e) => state.value = StudentDetailedFeesFetchFailure(e.toString()));
  }

  bool isTransactionPending() {
    if (state.value is StudentDetailedFeesFetchSuccess) {
      return (state.value as StudentDetailedFeesFetchSuccess)
          .childFees
          .isAnotherFeeTransactionPending;
    }
    return false;
  }
}
