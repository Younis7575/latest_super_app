import 'package:get/get.dart';
import 'package:fuodz/fitness/models/dashboard_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class FitnessHomeController extends GetxController {
  var dashboardResponse = DashboardResponse().obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    fetchDashboardData();
    super.onInit();
  }

  Future<void> fetchDashboardData() async {
    isLoading.value = true;
    try {
      dashboardResponse.value = await getDashboardApi();
      print("Fitness Home ${dashboardResponse}"); 
    } catch (e) {
      print("Fitness Home error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
