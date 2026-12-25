import 'package:get/get.dart';

class TipsController extends GetxController {
  var select = false.obs;

  void toggleSelect() {
    select.value = !select.value;
  }
}
