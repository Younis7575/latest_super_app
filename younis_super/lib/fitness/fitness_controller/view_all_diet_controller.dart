import 'package:get/get.dart';
import 'package:fuodz/fitness/models/diet_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';


class ViewAllDietController extends GetxController {
  var mDietList = <DietModel>[].obs; // Observable list of diet models
  var page = 1.obs; // Observable for the current page
  var numPage = 0.obs; // Observable for the total number of pages
  var isLoading = false.obs; // Observable for loading state
  var isLastPage = false.obs; // Observable for the last page state

  final bool? isFeatured;
  final bool? isCategory;
  final int? mCategoryId;
  final bool? isAssign;
  final bool? isFav;

  ViewAllDietController({
    this.isFeatured,
    this.isCategory,
    this.mCategoryId,
    this.isAssign,
    this.isFav,
  });

  @override
  void onInit() {
    super.onInit();
    fetchDietData();
  }

  Future<void> fetchDietData() async {
    isLoading.value = true; // Start loading
    try {
      var response = await getDietApi(
        page: page.value,
        isFeatured == true ? "yes" : "no",
        isCategory,
        isAssign: isAssign,
        categoryId: mCategoryId,
        isFav: isFav,
      );

      numPage.value = response.pagination!.totalPages!;

      if (page.value == 1) {
        mDietList.clear(); // Clear the list on the first page
      }

      mDietList.addAll(response.data!); // Add new diet data to the list
    } catch (e) {
      isLastPage.value = true; // Set to last page on error
    } finally {
      isLoading.value = false; // Stop loading
    }
  }

  void loadMoreDiets() {
    if (!isLastPage.value && !isLoading.value) {
      page.value++; // Increment the page number
      fetchDietData(); // Fetch new data
    }
  }
}
