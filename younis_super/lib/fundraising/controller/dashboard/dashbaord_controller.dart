import 'package:fuodz/fundraising/backend/model/dashbaord/dashboard_model.dart';
import 'package:get/get.dart';

import '../../backend/services/api_services.dart';

class FundraisingDashboardController extends GetxController {
  RxString id = "".obs;
  @override
  void onInit() {
    getDashboard();

    super.onInit();
  }

  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  // DashboardModel? _dashbaordModel;

  DashboardModel dashbaordModel = DashboardModel();

  // --------------------------- Api function ----------------------------------

  // profile process function
  Future<DashboardModel> getDashboard() async {
    _isLoading.value = true;
    update();
    var value = await ApiServices.dashbordApi();

    // .then((value) {
    // ignore: unnecessary_statements

    dashbaordModel = value;
    _isLoading.value = false;
    update();
    // }).catchError((onError) {
    //   print(onError);
    // });

    _isLoading.value = false;
    update();
    return dashbaordModel;
  }
  //

//   late NoAuthDashboardModel _noAuthDashboardModel;

//   NoAuthDashboardModel get noAuthDashboardModel => _noAuthDashboardModel;

//   // --------------------------- Api function ----------------------------------
//   // profile process function
//   Future<NoAuthDashboardModel> guestDashboard() async {
//     // ignore: unnecessary_statements
//     log("prining dahsboard3");
//     _isLoading.value = true;
//     update();
//     await ApiServices.guestDashbordApi("en").then((value) {
//       _noAuthDashboardModel = value!;
//       _isLoading.value = false;
//       update();
//     }).catchError((onError) {
//       print(onError);
//     });

//     _isLoading.value = false;
//     update();
//     return _noAuthDashboardModel;
//   }
}
