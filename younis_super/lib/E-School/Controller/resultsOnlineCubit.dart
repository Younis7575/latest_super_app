import 'package:fuodz/utils/safe.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/resultOnline.dart';
import 'package:fuodz/E-School/data/repositories/resultRepository.dart';

class ResultsOnlineController extends GetxController {
  final ResultOnlineRepository resultOnlineRepository;

  // Define reactive state properties
  var results = <ResultOnline>[].obs;
  var totalPage = 1.obs;
  var currentPage = 1.obs;
  var moreResultsOnlineFetchError = false.obs;
  var fetchMoreResultsOnlineInProgress = false.obs;

  var isLoading = true.obs;
  var errorMessage = ''.obs;

  ResultsOnlineController(this.resultOnlineRepository);

  Future<void> fetchResultsOnline({
    required bool useParentApi,
    required int childId,
    required int subjectId,
    int? page,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      moreResultsOnlineFetchError.value = false;
      results.clear(); // Clear previous results if needed
      currentPage.value = 1; // Reset current page

      final result = await resultOnlineRepository.getResultOnline(
        childId: childId,
        subjectId: subjectId,
        page: page,
        useParentApi: useParentApi,
      );

      results.addAll(Safe.listOf<ResultOnline>(result['results']));
      currentPage.value = result['currentPage'] ?? 1;
      totalPage.value = result['totalPage'] ?? 1;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  bool hasMore() {
    return currentPage.value < totalPage.value;
  }

  Future<void> fetchMoreResultsOnline({
    required bool useParentApi,
    required int childId,
    required int subjectId,
  }) async {
    if (fetchMoreResultsOnlineInProgress.value || !hasMore()) {
      return; // Prevent multiple fetches or if no more results
    }

    fetchMoreResultsOnlineInProgress.value = true;

    try {
      final moreResultsOnline = await resultOnlineRepository.getResultOnline(
        useParentApi: useParentApi,
        childId: childId,
        subjectId: subjectId,
        page: currentPage.value + 1,
      );

      results.addAll(Safe.listOf<ResultOnline>(moreResultsOnline['results']));
      currentPage.value = moreResultsOnline['currentPage'];
      totalPage.value = moreResultsOnline['totalPage'];
      moreResultsOnlineFetchError.value = false; // Reset error state
    } catch (e) {
      moreResultsOnlineFetchError.value = true; // Set error state
    } finally {
      fetchMoreResultsOnlineInProgress.value = false; // Reset loading state
    }
  }
}
