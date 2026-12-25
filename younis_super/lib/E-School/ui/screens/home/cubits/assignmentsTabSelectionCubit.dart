import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:get/get.dart';

class AssignmentsTabSelectionState {
  // Assigned or completed
  String assignmentFilterTabTitle;
  int assignmentFilterBySubjectId;

  AssignmentsTabSelectionState({
    required this.assignmentFilterBySubjectId,
    required this.assignmentFilterTabTitle,
  });
}

class AssignmentsTabSelectionController extends GetxController {
  // Initial state
  var state = AssignmentsTabSelectionState(
    assignmentFilterBySubjectId: 0,
    assignmentFilterTabTitle: assignedKey,
  ).obs;

  // Method to change the assignment filter tab title
  void changeAssignmentFilterTabTitle(String assignmentFilterTabTitle) {
    state.update((val) {
      val?.assignmentFilterTabTitle = assignmentFilterTabTitle;
    });
  }

  // Method to change the assignment filter by subject ID
  void changeAssignmentFilterBySubjectId(int assignmentFilterBySubjectId) {
    state.update((val) {
      val?.assignmentFilterBySubjectId = assignmentFilterBySubjectId;
    });
  }

  // Method to check if the assignment is submitted
  int isAssignmentSubmitted() {
    return state.value.assignmentFilterTabTitle == assignedKey ? 0 : 1;
  }
}
