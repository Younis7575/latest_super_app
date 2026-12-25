import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/tickets/ui/categories/ticket_category_view.dart';
import 'package:fuodz/tickets/ui/dashboard/ticket_dashboard_controller.dart';
import 'package:fuodz/tickets/ui/my_ticket/my_ticket_view.dart';
import 'package:get/get.dart';
import 'package:fuodz/tickets/ui/bottom_bar/bottom_bar_controller.dart';
import 'package:fuodz/tickets/ui/my_tickets.dart';
import '../dashboard/ticket_dashboard_view.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class TicketBottomBar extends StatelessWidget {
  const TicketBottomBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final BottomBarController controller = Get.put(BottomBarController());
   
        Get.put(TicketDashboardController());

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: [ 
              TicketDashboardView(),
              TicketCategoryView(), 
              MyTicket(),
            ],
          )),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTabIndex,
          backgroundColor: PaintColor.appBarColor,
          selectedItemColor: AppColor.primaryColor,
          unselectedItemColor: PaintColor.unselectedAppbarTextColor,
          items: [
            BottomNavigationBarItem(
                icon: Image.asset(
                  gifpath.home2,
                  color: PaintColor.iconColor2,
                  height: 30,
                  width: 25,
                ),
                label: "Home"),
            BottomNavigationBarItem(
                icon: Image.asset(
                  gifpath.category,
                  color: PaintColor.iconColor2,
                  height: 30,
                  width: 25,
                ),
                label: "Categories"),
            BottomNavigationBarItem(
                icon: Image.asset(
                  gifpath.ticket,
                  color: PaintColor.iconColor2,
                  height: 30,
                  width: 25,
                ),
                label: "My Ticket"),
          ],
        ),
      ),
    );
  }
}

class testing extends StatelessWidget {
  const testing({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Testing"),
      ),
    );
  }
}
