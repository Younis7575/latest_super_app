import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/ui/screens/reports/models/examList.dart';
import 'package:fuodz/E-School/ui/screens/reports/repositories/reportRepository.dart';
import 'package:get/get.dart';

class OnlineExamReportController extends GetxController {
  final ReportRepository _reportRepository;

  var totalExams = 0.obs;
  var attempted = 0.obs;
  var missedExams = 0.obs;
  var totalMarks = '0'.obs;
  var totalObtainedMarks = '0'.obs;
  var percentage = '0'.obs;
  final examList = Rxn<ExamList>();
  var subjectId = 0.obs;
  var currentPage = 1.obs;
  var totalPage = 1.obs;

  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var fetchMoreOnlineExamReportInProgress = false.obs;
  var moreOnlineExamReportFetchError = false.obs;

  OnlineExamReportController(this._reportRepository);

  void _show(Map<String, dynamic> report) {
    totalExams.value = report['totalExams'];
    attempted.value = report['attempted'];
    missedExams.value = report['missedExams'];
    totalObtainedMarks.value = Safe.str(report['totalObtainedMarks']);
    totalMarks.value = Safe.str(report['totalMarks']);
    percentage.value = Safe.str(report['percentage']);
    final ExamList list = report['examList'];
    currentPage.value = list.currentPage!;
    totalPage.value = list.lastPage!;
  }

  Future<void> getExamOnlineReport({
    required int subjectId,
    required int childId,
    required bool useParentApi,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final report = await _reportRepository.getExamOnlineReport(
        subjectId: subjectId,
        childId: childId,
        useParentApi: useParentApi,
      );
      examList.value = report['examList'];
      this.subjectId.value = subjectId;
      _show(report);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  bool hasMore() => currentPage.value < totalPage.value;

  Future<void> getMoreExamOnlineReport({
    required int childId,
    required bool useParentApi,
  }) async {
    if (fetchMoreOnlineExamReportInProgress.value) return;

    fetchMoreOnlineExamReportInProgress.value = true;
    moreOnlineExamReportFetchError.value = false;
    try {
      final report = await _reportRepository.getExamOnlineReport(
        childId: childId,
        useParentApi: useParentApi,
        page: currentPage.value + 1,
        subjectId: subjectId.value,
      );
      examList.value!.data!.addAll(report['examList'].data!);
      examList.refresh();
      _show(report);
    } catch (e) {
      moreOnlineExamReportFetchError.value = true;
    } finally {
      fetchMoreOnlineExamReportInProgress.value = false;
    }
  }
}
