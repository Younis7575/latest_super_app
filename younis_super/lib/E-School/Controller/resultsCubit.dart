import 'package:fuodz/utils/safe.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/result.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';

class ResultsController extends GetxController {
  final StudentRepository _studentRepository;

  // Define reactive state properties
  var results = <Result>[].obs;
  var totalPage = 1.obs;
  var currentPage = 1.obs;
  var moreResultsFetchError = false.obs;
  var fetchMoreResultsInProgress = false.obs;
  var isLoading = true.obs;

  ResultsController(this._studentRepository);

  var errorMessage = ''.obs;

  Future<void> fetchResults({required bool useParentApi, int? childId}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      results.clear(); // Clear previous results if needed
      currentPage.value = 1; // Reset current page
      fetchMoreResultsInProgress.value = false; // Reset loading state
      moreResultsFetchError.value = false; // Reset error state

      var result = await _studentRepository.fetchExamResults(
        childId: childId ?? 0,
        useParentApi: useParentApi,
      );

      results.addAll(Safe.listOf<Result>(result['results']));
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

  Future<void> fetchMoreResults({required bool useParentApi, int? childId}) async {
    if (fetchMoreResultsInProgress.value) {
      return; // Prevent multiple fetches
    }

    if (!hasMore()) {
      return; // No more results to fetch
    }

    fetchMoreResultsInProgress.value = true;

    try {
      final moreResults = await _studentRepository.fetchExamResults(
        childId: childId ?? 0,
        useParentApi: useParentApi,
        page: currentPage.value + 1,
      );

      results.addAll(Safe.listOf<Result>(moreResults['results']));
      currentPage.value = moreResults['currentPage'];
      totalPage.value = moreResults['totalPage'];
      fetchMoreResultsInProgress.value = false;
    } catch (e) {
      moreResultsFetchError.value = true; // Set error state
      fetchMoreResultsInProgress.value = false;
    }
  }
}
