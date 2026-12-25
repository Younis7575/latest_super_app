import 'package:get/get.dart';

import '../controllers/catedetails_controller.dart';

class CategoryDetailsScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryDetailsScreenController>(
      () => CategoryDetailsScreenController(),
    );
  }
}
