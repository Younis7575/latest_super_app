import 'package:get/get.dart';
import 'package:fuodz/fitness/models/body_part_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/main.dart';

class ViewBodyPartController extends GetxController {
  var bodyPartList = <BodyPartModel>[].obs; // Observable list of body parts
  var page = 1.obs; // Observable for current page
  var numPage = 0.obs; // Observable for total pages
  var isLoading = false.obs; // Observable for loading state
  var isLastPage = false.obs; // Observable for last page state

  @override
  void onInit() {
    super.onInit();
    fetchBodyPartData();
  }

  Future<void> fetchBodyPartData() async {
    isLoading.value = true; // Start loading
    try {
      var response = await getBodyPartApi(page.value);
      numPage.value = response.pagination!.totalPages!;

      if (page.value == 1) {
        bodyPartList.clear(); // Clear the list for the first page
      }

      bodyPartList.addAll(response.data!); // Add new body part data to the list
    } catch (e) {
      isLastPage.value = true; // Set to last page on error
    } finally {
      isLoading.value = false; // Stop loading
    }
  }

  void loadMoreBodyParts() {
    if (!isLastPage.value && !isLoading.value) {
      page.value++; // Increment the page number
      fetchBodyPartData(); // Fetch new data
    }
  }
}
