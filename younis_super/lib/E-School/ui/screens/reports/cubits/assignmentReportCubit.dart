import 'package:get/get.dart';
import 'package:fuodz/E-School/ui/screens/reports/models/assignmentList.dart';
import 'package:fuodz/E-School/ui/screens/reports/repositories/reportRepository.dart';

class AssignmentReportController extends GetxController {
  final ReportRepository _reportRepository;

  // Reactive variables for state management
  var assignments = 0.obs;
  var submittedAssignments = 0.obs;
  var unsubmittedAssignments = 0.obs;
  var totalPoints = '0'.obs;
  var totalObtainedPoints = '0'.obs;
  var percentage = '0'.obs;
  var submittedAssignmentWithPointsData = AssignmentList(currentPage: null, data: [], from: null, lastPage: null, perPage: null, to: null, total: null).obs;
  var subjectId = 0.obs;
  var fetchMoreAssignmentReportInProgress = false.obs;
  var moreAssignmentReportFetchError = false.obs;
  var currentPage = 1.obs;
  var totalPage = 1.obs;

  var isLoading = true.obs;
  var errorMessage = ''.obs;

  AssignmentReportController(this._reportRepository);

  Future<void> getAssignmentReport({
    required int subjectId,
    required int childId,
    required bool useParentApi,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final assignmentDetailed = await _reportRepository.getAssignmentReport(
        subjectId: subjectId,
        childId: childId,
        useParentApi: useParentApi,
      );

      submittedAssignmentWithPointsData.value = assignmentDetailed['assignmentList'];
      assignments.value = assignmentDetailed['assignments'];
      submittedAssignments.value = assignmentDetailed['submittedAssignments'];
      unsubmittedAssignments.value = assignmentDetailed['unsubmittedAssignments'];
      totalObtainedPoints.value = assignmentDetailed['totalObtainedPoints'];
      totalPoints.value = assignmentDetailed['totalPoints'];
      percentage.value = assignmentDetailed['percentage'];
      currentPage.value = submittedAssignmentWithPointsData.value.currentPage!;
      totalPage.value = submittedAssignmentWithPointsData.value.lastPage!;
      this.subjectId.value = subjectId;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  bool hasMore() {
    return currentPage.value < totalPage.value;
  }

  Future<void> getMoreAssignmentReport({
    required int childId,
    required bool useParentApi,
  }) async {
    if (fetchMoreAssignmentReportInProgress.value) return;

    fetchMoreAssignmentReportInProgress.value = true;

    try {
      final moreReport = await _reportRepository.getAssignmentReport(
        childId: childId,
        useParentApi: useParentApi,
        page: currentPage.value + 1,
        subjectId: subjectId.value,
      );

      // Add more assignments into existing assignment list
      submittedAssignmentWithPointsData.value.data!
          .addAll(moreReport['assignmentList'].data!);
      submittedAssignmentWithPointsData.refresh();

      assignments.value = moreReport['assignments'];
      submittedAssignments.value = moreReport['submittedAssignments'];
      unsubmittedAssignments.value = moreReport['unsubmittedAssignments'];
      totalObtainedPoints.value = moreReport['totalObtainedPoints'];
      totalPoints.value = moreReport['totalPoints'];
      currentPage.value++;
      fetchMoreAssignmentReportInProgress.value = false;
      moreAssignmentReportFetchError.value = false;
    } catch (e) {
      fetchMoreAssignmentReportInProgress.value = false;
      moreAssignmentReportFetchError.value = true;
    }
  }
}
