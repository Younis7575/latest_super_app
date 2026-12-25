import 'package:get/get.dart';
import 'package:fuodz/fitness/models/product_category_response.dart';
import 'package:fuodz/fitness/models/product_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ProductController extends GetxController {
  var mProductCategoryList = <ProductCategoryModel>[].obs;
  var mProductList = <ProductModel>[].obs;
  var mSearchProductList = <ProductModel>[].obs;
  var isLastPage = false.obs;
  var isLoading = false.obs;
  var page = 1.obs;
  var numPage = 0.obs;
  var mSearchValue = "".obs;

  @override
  void onInit() {
    super.onInit();
    getProductData();
  }

  void getProductData() async {
    isLoading.value = true;
    try {
      var categories = await getProductCategoryApi();
      mProductCategoryList.assignAll(categories.data!);
      getProductDataAPI();
    } catch (e) {
      print("Fitness products error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void getProductDataAPI() async {
    try {
      var response = await getProductApi(mSearch: mSearchValue.value);
      numPage.value = response.pagination!.totalPages!;
      isLastPage.value = false;
      if (page.value == 1) {
        mProductList.clear();
      }
      mProductList.addAll(response.data!);
    } catch (e) {
      isLastPage.value = true;
    }
  }

  void updateSearchValue(String value) {
    mSearchValue.value = value;
    getProductDataAPI();
  }
}
