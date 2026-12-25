import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/models/walk_through_model.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

class WalkThroughController extends GetxController {
  var walkList = <WalkThroughModel>[].obs; // Observable list for walk-through items
  var currentIndex = 0.obs; // Observable for current index of page view

  @override
  void onInit() {
    super.onInit();
    init(); // Initialize walk-through list
  }

  void init() {
    // Add walk-through items
    walkList.add(WalkThroughModel(image: ic_walk1, title: WALK1_TITLE));
    walkList.add(WalkThroughModel(image: ic_walk2, title: WALK2_TITLE));
    walkList.add(WalkThroughModel(image: ic_walk3, title: WALK3_TITLE));
  }

  void setCurrentIndex(int index) {
    currentIndex.value = index; // Update current index
  }
}
