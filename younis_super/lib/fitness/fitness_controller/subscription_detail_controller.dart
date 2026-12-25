import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/models/subscribePlan_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/models/subscribePlan_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

class SubscriptionController extends GetxController {
  var subscriptionPlanList = <SubscriptionPlan>[].obs;
  var isLoading = false.obs;
  var page = 1.obs;
  var numPage = 0.obs;
  var isLastPage = false.obs;
  var select = true.obs;

  void init() {
    getSubscriptionList();
  }

  Future<void> getSubscriptionList() async {
    isLoading.value = true;
    try {
      var value = await getSubScriptionPlanList(page: page.value);
      isLoading.value = false;
      numPage.value = value.pagination!.totalPages!;
      isLastPage.value = false;
      if (page.value == 1) {
        subscriptionPlanList.clear();
      }
      subscriptionPlanList.addAll(value.data!);
    } catch (e) {
      isLastPage.value = true;
      isLoading.value = false;
    }
  }

  Future<void> cancelPackage(String subscriptionId) async {
    Map req = {
      "id": subscriptionId,
    };
    try {
      var value = await cancelPlanApi(req);
      // await getUSerDetail(Get.context! );
      // userStore.isSubscribe = 0;
      toast(value.message);
      Get.back();
    } catch (e) {
      print(e.toString());
    }
  }

  Color getTextColor(String? state) {
    switch (state) {
      case ACTIVE:
        return GreenColor;
      case INACTIVE:
        return Colors.grey;
      case CANCELLED:
        return RedColor;
      case EXPIRED:
        return YellowColor;
      default:
        return Colors.black;
    }
  }

  Color getBgColor(String? state) {
    switch (state) {
      case ACTIVE:
        return GreenColor.withOpacity(0.15);
      case INACTIVE:
        return Colors.grey.withOpacity(0.10);
      case CANCELLED:
        return RedColor.withOpacity(0.10);
      case EXPIRED:
        return YellowColor.withOpacity(0.5);
      default:
        return Colors.black;
    }
  }
}

