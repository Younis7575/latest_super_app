import 'package:fuodz/social/helper/imports/common_import.dart'; 

class SocialDashboardController extends GetxController {
  var currentIndex = 0;
  var unreadMsgCount = 0;
  var isLoading = false;

  void indexChanged(int index) {
    currentIndex = index;
    update();
  }
}
