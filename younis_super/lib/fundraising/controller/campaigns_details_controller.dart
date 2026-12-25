// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:get/get.dart';

import '../backend/model/drawer/campaign_details_model.dart';
import '../backend/services/api_services.dart';
import 'dashboard/dashbaord_controller.dart';

class CampaigngDetailsController extends GetxController {
  final dashboardController = Get.put(FundraisingDashboardController());
  RxBool isViewMore = true.obs;

  @override
  void onInit() {
    campaignDetailsGet();
    super.onInit();
  }

  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  late CampaignDetailsModel _campaignDetailsModel;

  CampaignDetailsModel get campaignDetailsModel => _campaignDetailsModel;

  // --------------------------- Api function ----------------------------------
  // profile process function
  Future<CampaignDetailsModel> campaignDetailsGet() async {
    _isLoading.value = true;
    update();
    await ApiServices.campaignDetailsAPi(dashboardController.id.value)
        .then((value) {
      _campaignDetailsModel = value!;

      update();
      // }).catchError((onError) {
      //   print(onError);
    });

    _isLoading.value = false;
    update();
    return _campaignDetailsModel;
  }
}
