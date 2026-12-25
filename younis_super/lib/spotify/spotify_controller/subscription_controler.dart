import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../model/subscriptionmodel.dart';
import '../utils/constant.dart';
import '../webservice/apiservices.dart';

class SubscriptionController extends GetxController {
  // Observable variables
  var subscriptionModel = SubscriptionModel().obs;
  var loading = false.obs;

  Future<void> getPackages() async {
    debugPrint("getPackages userID :==> ${Constant.userID}");
    loading.value = true;
    
    // Fetch subscription packages from the API
    subscriptionModel.value = await ApiService().subscriptionPackage();
    
    debugPrint("get_package status :==> ${subscriptionModel.value.status}");
    debugPrint("get_package message :==> ${subscriptionModel.value.message}");
    
    loading.value = false;
  }

  void setLoading(bool isLoading) {
    loading.value = isLoading;
  }

  void clearProvider() {
    debugPrint("<================ clearSubscriptionProvider ================>");
    // Resetting the subscription model if needed
    subscriptionModel.value = SubscriptionModel();
  }
}
