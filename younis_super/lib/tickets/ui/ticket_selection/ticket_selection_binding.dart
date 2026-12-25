import 'package:fuodz/tickets/ui/ticket_selection/ticket_selection_controller.dart';
import 'package:get/get.dart';

class TicketSelectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TicketSelectionController>(
          () => TicketSelectionController(),
    );
  }
}
