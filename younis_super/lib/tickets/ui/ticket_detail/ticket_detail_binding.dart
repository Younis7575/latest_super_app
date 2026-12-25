import 'package:fuodz/tickets/ui/dashboard/ticket_dashboard_controller.dart';
import 'package:fuodz/tickets/ui/ticket_detail/ticket_detail_controller.dart';
import 'package:get/get.dart';

class TicketDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TicketDashboardController>(
          () => TicketDashboardController(),
    );  Get.lazyPut<TicketDetailController>(
          () => TicketDetailController(),
    );
  }
}
