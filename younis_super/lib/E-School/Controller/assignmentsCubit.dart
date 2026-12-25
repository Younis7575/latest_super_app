import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/assignment.dart';
import 'package:fuodz/E-School/data/repositories/assignmentRepository.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';

class AssignmentsController extends GetxController {
  final AssignmentRepository _assignmentRepository;

  var assignments = <Assignment>[].obs;
  var isLoading = false.obs;
  var hasMoreAssignments = true.obs;
  var fetchMoreAssignmentsInProgress = false.obs;
  var errorMessage = ''.obs;
  var currentPage = 1.obs;
  var totalPage = 1.obs;
  var subjectId = 0.obs;

  AssignmentsController(this._assignmentRepository);

  int assignmentFilterBySubjectId = 0;

  String assignmentFilterTabTitle = assignedKey;

  get state => null;

  // Fetch assignments
  Future<void> fetchAssignments({
    int? page,
    int? assignmentId,
    int? subjectId,
    required int isSubmitted,
    required int childId,
    required bool useParentApi,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final value = await _assignmentRepository.fetchAssignments(
        childId: childId,
        useParentApi: useParentApi,
        assignmentId: assignmentId,
        page: page,
        subjectId: subjectId,
        isSubmitted: isSubmitted,
      );

      assignments.assignAll(value['assignments']);
      currentPage.value = value['currentPage'];
      totalPage.value = value['totalPage'];
      hasMoreAssignments.value = currentPage.value < totalPage.value;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch more assignments (for pagination)
  Future<void> fetchMoreAssignments({
    required int childId,
    required bool useParentApi,
    required int isSubmitted,
  }) async {
    if (fetchMoreAssignmentsInProgress.value || !hasMoreAssignments.value) {
      return;
    }
    fetchMoreAssignmentsInProgress.value = true;
    try {
      final moreAssignmentsResult = await _assignmentRepository.fetchAssignments(
        childId: childId,
        useParentApi: useParentApi,
        isSubmitted: isSubmitted,
        page: currentPage.value + 1,
        subjectId: subjectId.value,
      );

      assignments.addAll(moreAssignmentsResult['assignments']);
      currentPage.value = moreAssignmentsResult['currentPage'];
      totalPage.value = moreAssignmentsResult['totalPage'];
      hasMoreAssignments.value = currentPage.value < totalPage.value;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      fetchMoreAssignmentsInProgress.value = false;
    }
  }

  // Update an assignment
  void updateAssignments(Assignment assignment) {
    int assignmentIndex = assignments.indexWhere((element) => element.id == assignment.id);
    if (assignmentIndex != -1) {
      assignments[assignmentIndex] = assignment;
    }
  }

  // Get assigned assignments
  List<Assignment> getAssignedAssignments() {
    return assignments.where((element) => element.assignmentSubmission.id == 0).toList();
  }

  // Get submitted assignments
  List<Assignment> getSubmittedAssignments() {
    return assignments.where((element) => element.assignmentSubmission.id != 0).toList();
  }

  int isAssignmentSubmitted() =>
      assignmentFilterTabTitle == assignedKey ? 0 : 1;

  void changeAssignmentFilterBySubjectId(int subjectId) {
    assignmentFilterBySubjectId = subjectId;
    this.subjectId.value = subjectId;
    update();
  }

  void changeAssignmentFilterTabTitle(String tabTitle) {
    assignmentFilterTabTitle = tabTitle;
    update();
  }

  bool hasMore() => hasMoreAssignments.value;
}
