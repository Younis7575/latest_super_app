import 'package:fuodz/tickets/ui/dashboard/ticket_dashboard_controller.dart';
import 'package:get/get.dart';

class TicketDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TicketDashboardController>(
      () => TicketDashboardController(),
    );
  }
}
