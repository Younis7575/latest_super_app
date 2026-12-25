import 'package:fuodz/tickets/ui/ticket_confirm/ticket_confirm_controller.dart';
import 'package:get/get.dart';

class TicketConfirmBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TicketConfirmController>(
          () => TicketConfirmController(),
    );
  }
}
