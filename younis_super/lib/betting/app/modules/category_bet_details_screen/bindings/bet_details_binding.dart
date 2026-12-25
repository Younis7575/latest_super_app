import 'package:get/get.dart';

import '../controllers/betDetcontroller.dart';

class CategoryBetDetailsScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryBetDetailsScreenController>(
      () => CategoryBetDetailsScreenController(),
    );
  }
}
