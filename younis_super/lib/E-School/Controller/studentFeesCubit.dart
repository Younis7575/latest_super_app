import 'package:fuodz/E-School/data/models/paidFees.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

abstract class StudentFeesState {}

class StudentFeesInitial extends StudentFeesState {}

class StudentFeesFetchSuccess extends StudentFeesState {
  final List<PaidFees> feesList;

  StudentFeesFetchSuccess({required this.feesList});
}

class StudentFeesFetchFailure extends StudentFeesState {
  final String errorMessage;

  StudentFeesFetchFailure(this.errorMessage);
}

class StudentFeesFetchInProgress extends StudentFeesState {}

class StudentFeesController extends GetxController {
  final StudentRepository _studentRepository;

  final state = Rx<StudentFeesState>(StudentFeesInitial());

  StudentFeesController(this._studentRepository);

  void fetchStudentFeesList({int? childId, required int currentSessionYearId}) {
    state.value = StudentFeesFetchInProgress();
    _studentRepository.fetchFeesList(childId: childId ?? 0).then((value) {
      List<PaidFees> tempList = value;
      if (tempList.length > 1) {
        if (tempList[0].sessionYearId != currentSessionYearId) {
          for (int i = 1; i < tempList.length; i++) {
            // making current session year fees first (if exists)
            if (tempList[i].sessionYearId == currentSessionYearId) {
              tempList.insert(0, value[i]);
              tempList.removeAt(i + 1);
              break;
            }
          }
        }
      }
      state.value = StudentFeesFetchSuccess(feesList: tempList);
    }).catchError((e) {
      state.value = StudentFeesFetchFailure(e.toString());
    });
  }
}
