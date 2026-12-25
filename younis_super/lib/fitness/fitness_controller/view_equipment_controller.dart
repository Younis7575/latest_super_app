import 'package:get/get.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ViewEquipmentController extends GetxController {
  var equipmentList = <EquipmentModel>[].obs; // Observable list
  var isLoading = false.obs; // Observable loading state
  var page = 1.obs; // Current page
  int? numPage; // Total pages

  @override
  void onInit() {
    super.onInit();
    fetchEquipmentData();
  }

  void fetchEquipmentData() async {
    isLoading.value = true;
    try {
      var response = await getEquipmentListApi(page: page.value);
      isLoading.value = false;
      numPage = response.pagination?.totalPages;
      if (page.value == 1) {
        equipmentList.clear(); // Clear the list on the first page
      }
      equipmentList.addAll(response.data!); // Add new items to the list
    } catch (e) {
      isLoading.value = false;
      // Handle error if needed
    }
  }

  void loadMoreEquipment() {
    if (numPage != null && page.value < numPage!) {
      page.value++;
      fetchEquipmentData(); // Fetch data for the next page
    }
  }
}
