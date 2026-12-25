// import 'package:fuodz/constants/api.dart';
// import 'package:get/get.dart';
// import '../backend/services/api_endpoint.dart';
// import '../backend/services/api_services.dart';
// import '../backend/local_storage/local_storage.dart';
// import '../backend/model/auth/basic_setting_model.dart';

// class AppSettingsController extends GetxController {
//   final List<OnboardScreen> onboardScreen = [];

//   RxString splashImagePath = ''.obs;
//   @override
//   void onInit() {
//     getSplashAndOnboardData();
//     super.onInit();
//   }

//   final _isLoading = false.obs;
//   bool get isLoading => _isLoading.value;

//   late BasicSettingModel _appSettingsModel;
//   BasicSettingModel get appSettingsModel => _appSettingsModel;

//   Future<BasicSettingModel> getSplashAndOnboardData() async {
//     _isLoading.value = true;
//     update();

//     await ApiServices.basicSettingApi().then((value) {
//       _appSettingsModel = value!;

       

//       update();
//       _isLoading.value = false;
//       update();
//     }).catchError((onError) {
//       print(onError);
//       _isLoading.value = false;
//     });
//     _isLoading.value = false;
//     update();
//     return _appSettingsModel;
//   }

  
// }
