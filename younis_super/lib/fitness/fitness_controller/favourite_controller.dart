import 'package:get/get.dart';

class FavouriteController extends GetxController {
  var isWorkoutSelected = true.obs; // Observable for tab selection

  void toggleSelection() {
    isWorkoutSelected.value = !isWorkoutSelected.value; // Toggle selection
  }
}
