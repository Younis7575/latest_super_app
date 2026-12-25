import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:get/get.dart';

class ExamTabSelectionState {
  final String examFilterTabTitle;
  final int examFilterBySubjectId;

  ExamTabSelectionState({
    required this.examFilterBySubjectId,
    required this.examFilterTabTitle,
  });
}

class ExamTabSelectionController extends GetxController {
  var isLoading = false.obs;
  var state = ExamTabSelectionState(
    examFilterBySubjectId: 0,
    examFilterTabTitle: offlineKey,
  ).obs;

  int get examFilterBySubjectId => state.value.examFilterBySubjectId;

  // Change the filter tab title
  void changeExamFilterTabTitle(String examFilterTabTitle) {
    state.value = ExamTabSelectionState(
      examFilterBySubjectId: state.value.examFilterBySubjectId,
      examFilterTabTitle: examFilterTabTitle,
    );
  }

  // Change the filter by subject ID
  void changeExamFilterBySubjectId(int examFilterBySubjectId) {
    state.value = ExamTabSelectionState(
      examFilterBySubjectId: examFilterBySubjectId,
      examFilterTabTitle: state.value.examFilterTabTitle,
    );
  }

  // Check if the exam is online
  bool isExamOnline() {
    return state.value.examFilterTabTitle == onlineKey;
  }
}
