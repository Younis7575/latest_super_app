import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/category_diet_response.dart';
import '../models/diet_response.dart';
import '../network/rest_api.dart';
import '../utils/app_common.dart';



class DietController extends GetxController {
  var dietCategoryList = <CategoryDietModel>[].obs;
  var featuredDietList = <DietModel>[].obs;
  var otherDietList = <DietModel>[].obs;
  var dietList = <DietModel>[].obs;
  var isLoading = false.obs;
  var searchText = ''.obs;
  var searchController = TextEditingController();
  var searchValue = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getDietData();
  }

  void getDietData() async {
    isLoading.value = true;
    try {
      final categoryResponse = await getDietCategoryApi();
      dietCategoryList.value = categoryResponse.data!;

      final featuredResponse = await getDietApi("yes", false);
      featuredDietList.value = featuredResponse.data!;

      final otherResponse = await getDietApi("no", false);
      otherDietList.value = otherResponse.data!;

    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }

  void getDietDataAPI() async {
    isLoading.value = true;
    try {
      final searchResponse = await getSearchDietApi(mSearch: searchText.value);
      dietList.value = searchResponse.data!;
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }
}
