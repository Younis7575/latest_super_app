import 'package:fuodz/fundraising/views/screens/navabrbundung/funding_bottombar_controller.dart';
import 'package:get/get.dart';


class FundingBottomBarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FundingBottomBarController>(() => FundingBottomBarController());
  }
}
