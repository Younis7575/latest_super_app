import 'package:get/get.dart';

class AssignController extends GetxController {
  // Define a reactive variable to track selected tab
  var isWorkoutSelected = true.obs;

  // Method to toggle selection
  void toggleSelection() {
    isWorkoutSelected.value = !isWorkoutSelected.value;
  }
}
