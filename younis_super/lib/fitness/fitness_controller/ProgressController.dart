import 'package:fuodz/fitness/extensions/LiveStream.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

import '../main.dart';
class ProgressController extends GetxController {
  RxBool isWeight = false.obs;
  RxBool isHeartRate = false.obs;
  RxBool isPush = false.obs;

  @override
  void onInit() {
    super.onInit();
    init();
    // LiveStream().on(PROGRESS_SETTING, (_) {
    //   userStore.mProgressList.forEach((element) {
    //     if (element.id == 1) isWeight.value = element.isEnable!;
    //     if (element.id == 2) isHeartRate.value = element.isEnable!;
    //     if (element.id == 3) isPush.value = element.isEnable!;
    //   });
    // }
    // );
  }

  void init() async {
    // userStore.mProgressList.forEach((element) {
    //   if (element.id == 1) {
    //     isWeight.value = element.isEnable!;
    //     if (element.isEnable == true) getProgressApi(METRICS_WEIGHT);
    //   }
    //   if (element.id == 2) {
    //     isHeartRate.value = element.isEnable!;
    //     if (element.isEnable == true) getProgressApi(METRICS_HEART_RATE);
    //   }
    //   if (element.id == 3) {
    //     isPush.value = element.isEnable!;
    //     if (element.isEnable == true) getProgressApi(PUSH_UP_MIN_UNIT);
    //   }
    // });
  }
}
