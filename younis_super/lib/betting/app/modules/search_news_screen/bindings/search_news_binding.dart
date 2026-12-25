import 'package:get/get.dart';

import '../controllers/search_news_controller.dart';

class SearchNewsScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SearchNewsScreenController>(
      () => SearchNewsScreenController(),
    );
  }
}
