import 'package:get/get.dart';
import 'package:fuodz/fitness/models/category_diet_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/main.dart';

class ViewDietCategoryController extends GetxController {
  var dietCategoryList = <CategoryDietModel>[].obs; // Observable list of diet categories
  var page = 1.obs; // Observable for the current page
  var numPage = 0.obs; // Observable for the total pages
  var isLoading = false.obs; // Observable for loading state
  var isLastPage = false.obs; // Observable for last page state

  @override
  void onInit() {
    super.onInit();
    fetchDietCategoryData(); // Fetch data on initialization
  }

  Future<void> fetchDietCategoryData() async {
    isLoading.value = true; // Start loading
    try {
      var response = await getDietCategoryApi(page: page.value);
      numPage.value = response.pagination!.totalPages!;

      if (page.value == 1) {
        dietCategoryList.clear(); // Clear the list for the first page
      }

      dietCategoryList.addAll(response.data!); // Add new diet category data to the list
    } catch (e) {
      isLastPage.value = true; // Set to last page on error
    } finally {
      isLoading.value = false; // Stop loading
    }
  }

  void loadMoreDietCategories() {
    if (!isLastPage.value && !isLoading.value) {
      page.value++; // Increment the page number
      fetchDietCategoryData(); // Fetch new data
    }
  }
}
