import 'package:get/get.dart';
import 'package:fuodz/fitness/models/product_category_response.dart';
import 'package:fuodz/fitness/models/product_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/main.dart';

class ViewAllProductController extends GetxController {
  var mProductList = <ProductModel>[].obs; // Observable list of product models
  var page = 1.obs; // Observable for current page
  var numPage = 0.obs; // Observable for total pages
  var isLoading = false.obs; // Observable for loading state
  var isLastPage = false.obs; // Observable for last page state

  final bool? isCategory;
  final int? id;

  ViewAllProductController({this.isCategory, this.id});

  @override
  void onInit() {
    super.onInit();
    fetchAllProductData();
  }

  Future<void> fetchAllProductData() async {
    isLoading.value = true; // Start loading
    try {
      var response = await getProductApi(page: page.value, isCategory: isCategory, productId: id);
      numPage.value = response.pagination!.totalPages!;
      isLastPage.value = false;

      if (page.value == 1) {
        mProductList.clear(); // Clear the list for the first page
      }

      mProductList.addAll(response.data!); // Add new product data to the list
    } catch (e) {
      isLastPage.value = true; // Set to last page on error
    } finally {
      isLoading.value = false; // Stop loading
    }
  }

  void loadMoreProducts() {
    if (!isLastPage.value && !isLoading.value) {
      page.value++; // Increment the page number
      fetchAllProductData(); // Fetch new data
    }
  }
}
