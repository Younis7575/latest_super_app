import 'package:fuodz/E-School/data/models/exam.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

class ExamTimeTableState {
  final List<ExamTimeTable> examTimeTableList;
  final String? errorMessage;
  final bool isLoading;

  ExamTimeTableState({this.examTimeTableList = const [], this.errorMessage, this.isLoading = false});
}

class ExamTimeTableController extends GetxController {
  final StudentRepository _studentRepository;

  ExamTimeTableController(this._studentRepository);

  var state = ExamTimeTableState(isLoading: true).obs; // Observable state

  // Fetch the exam timetable
  void fetchStudentExamsList({
    required bool useParentApi,
    int? childId,
    required int examID,
  }) async {
    state.value = ExamTimeTableState(isLoading: true); // Reset state to initial
    try {
      final examTimeTableList = await _studentRepository.fetchExamTimeTable(
        examId: examID,
        childId: childId ?? 0,
        useParentApi: useParentApi,
      );
      state.value = ExamTimeTableState(examTimeTableList: examTimeTableList); // Update state with success
    } catch (e) {
      state.value = ExamTimeTableState(errorMessage: e.toString()); // Update state with error
    }
  }
}
