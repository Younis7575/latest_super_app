import 'package:get/get.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ViewLevelController extends GetxController {
  var levelList = <LevelModel>[].obs; // Observable list for levels
  var isLoading = false.obs; // Observable loading state
  var page = 1.obs; // Current page
  int? numPage; // Total pages
  bool isLastPage = false; // Flag to check if it's the last page

  @override
  void onInit() {
    super.onInit();
    fetchLevelData(); // Fetch data when initialized
  }

  void fetchLevelData() async {
    isLoading.value = true; // Set loading to true
    try {
      var response = await getLevelListApi(page: page.value);
      isLoading.value = false; // Set loading to false
      numPage = response.pagination?.totalPages; // Get total pages
      isLastPage = false; // Reset last page flag

      if (page.value == 1) {
        levelList.clear(); // Clear the list for the first page
      }
      levelList.addAll(response.data!); // Add new levels to the list
    } catch (e) {
      isLastPage = true; // Set last page flag on error
      isLoading.value = false; // Set loading to false
      // Handle error if needed
    }
  }

  void loadMoreLevels() {
    if (numPage != null && page.value < numPage!) {
      page.value++; // Increment the page
      fetchLevelData(); // Fetch data for the next page
    }
  }
}
