import 'package:get/get.dart';

import '../controllers/betdetcontroller.dart';

class UpComingBetDetailsScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpComingBetDetailsScreenController>(
      () => UpComingBetDetailsScreenController(),
    );
  }
}
