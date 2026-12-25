import 'package:get/get.dart';
import 'package:fuodz/fitness/models/product_category_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ViewProductCategoryController extends GetxController {
  var productCategoryList = <ProductCategoryModel>[].obs; // Observable list for product categories
  var isLoading = false.obs; // Observable loading state
  var page = 1.obs; // Current page
  int? numPage; // Total pages
  bool isLastPage = false; // Flag to check if it's the last page

  @override
  void onInit() {
    super.onInit();
    fetchProductCategoryData(); // Fetch data when initialized
  }

  void fetchProductCategoryData() async {
    isLoading.value = true; // Set loading to true
    try {
      var response = await getProductCategoryApi(page: page.value);
      isLoading.value = false; // Set loading to false
      numPage = response.pagination?.totalPages; // Get total pages

      if (page.value == 1) {
        productCategoryList.clear(); // Clear the list for the first page
      }
      productCategoryList.addAll(response.data!); // Add new categories to the list
    } catch (e) {
      isLastPage = true; // Set last page flag on error
      isLoading.value = false; // Set loading to false
      // Handle error if needed
    }
  }

  void loadMoreCategories() {
    if (numPage != null && page.value < numPage!) {
      page.value++; // Increment the page
      fetchProductCategoryData(); // Fetch data for the next page
    }
  }
}
