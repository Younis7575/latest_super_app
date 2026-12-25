import 'package:get/get.dart';

import '../controllers/add_com_controller.dart';

class CreateBetCommentScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateBetCommentScreenController>(
      () => CreateBetCommentScreenController(),
    );
  }
}
