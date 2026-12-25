
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';

import '../../backend/model/donation/donation_history_model.dart';
import '../../backend/services/api_services.dart';



//
// class DonationHistoryController extends GetxController {
//   @override
//   void onInit() {
//     donateHistoryGet();
//     super.onInit();
//   }
//
//   final _isLoading = false.obs;
//
//   bool get isLoading => _isLoading.value;
//
//   late DonationHistoryModel _donationHistoryModel;
//
//   DonationHistoryModel get donationHistoryModel => _donationHistoryModel;
//
//   // --------------------------- Api function ----------------------------------
//   // profile process function
//   Future<DonationHistoryModel> donateHistoryGet() async {
//     var id = await AuthServices.currentUser!.id;
//     _isLoading.value = true;
//     update();
//     var res = await ApiServices.donateHistoryApi(id);
//
//     _donationHistoryModel = res!;
//
//     _isLoading.value = false;
//     update();
//     // }).catchError((onError) {
//     //   print(onError);
//     // });
//
//     _isLoading.value = false;
//     update();
//     return _donationHistoryModel;
//   }
// }

import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';

import '../../backend/model/donation/donation_history_model.dart';
import '../../backend/services/api_services.dart';

class DonationHistoryController extends GetxController {
  @override
  void onInit() {
    donateHistoryGet();
    super.onInit();
  }

  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  // Change this to nullable
  DonationHistoryModel? _donationHistoryModel;

  // Add null check in getter
  DonationHistoryModel? get donationHistoryModel => _donationHistoryModel;

  // --------------------------- Api function ----------------------------------
  // profile process function
  Future<void> donateHistoryGet() async {
    var id = await AuthServices.currentUser!.id;
    _isLoading.value = true;
    update();
    var res = await ApiServices.donateHistoryApi(id);

    // Make sure to handle when the API response is null or invalid
    if (res != null) {
      _donationHistoryModel = res;
    }

    _isLoading.value = false;
    update();
  }
}

