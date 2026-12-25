// controllers/bottom_nav_controller.dart
import 'package:get/get.dart';

class BikeBottomNavController extends GetxController {
  var selectedIndex = 0.obs;

  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}
