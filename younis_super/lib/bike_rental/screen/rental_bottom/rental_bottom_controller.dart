import 'package:get/get.dart';

class RentalBottomController extends GetxController {
  // Selected index for bottom navigation
  var selectedIndex = 0.obs;

  // Method to update selected index
  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}

