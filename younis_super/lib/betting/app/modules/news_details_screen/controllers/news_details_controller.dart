import 'package:get/get.dart';
import 'package:fuodz/betting/app/data/models/response/news_list_model.dart';

class NewsDetailsScreenController extends GetxController {
  var news = News().obs;
  @override
  void onInit() {
    news.value = Get.arguments[0];
    super.onInit();
  }
}
