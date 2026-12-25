// import 'package:fuodz/fundraising/backend/model/drawer/campaign_model.dart';
// import 'package:get/get.dart';

// import '../../backend/services/api_services.dart';

// class CampaignController extends GetxController {
//   @override
//   void onInit() {
//     campaignGet();
//     super.onInit();
//   }

//   final _isLoading = false.obs;

//   bool get isLoading => _isLoading.value;

//   late CampaignModel _campaignModel;

//   CampaignModel get campaignModel => _campaignModel;

//   // --------------------------- Api function ----------------------------------
//   // profile process function
//   Future<CampaignModel> campaignGet() async {
//     _isLoading.value = true;
//     update();
//     await ApiServices.campaignAPi().then((value) {
//       _campaignModel = value!;

//       _isLoading.value = false;
//       update();
//     }).catchError((onError) {
//       print(onError);
//     });
//     _isLoading.value = false;
//     update();
//     return _campaignModel;
//   }
// }
