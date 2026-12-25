import 'package:get/get.dart';

import '../controllers/bet_partcontroller.dart';

class BetParticipantListScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BetParticipantListScreenController>(
      () => BetParticipantListScreenController(),
    );
  }
}
