

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/DashboardController.dart';
import 'package:fuodz/fitness/screens/chatting_screen.dart';
import 'package:fuodz/fitness/screens/product_screen.dart';
import 'package:fuodz/fitness/screens/diet_screen.dart'; 
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:velocity_x/velocity_x.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'package:get/get.dart';

class FitnessDashboardScreen extends StatefulWidget {
  
  const FitnessDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;

  @override
  State<FitnessDashboardScreen> createState() => _FitnessDashboardScreenState();
}

class _FitnessDashboardScreenState extends State<FitnessDashboardScreen> {
  final DashboardController controller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        color: context.cardColor,
        duration: const Duration(seconds: 1),
        child: Obx(() {
          return IndexedStack(
            index: controller.currentIndex.value,
            children: [
              HomeScreen(),
              DietScreen(),
              ProductScreen(),
              ProgressScreen(),
              // ProfileScreen(),
            ],
          );
        }),
      ),
      // floatingActionButton: Obx(() {
      //   return controller.currentIndex.value == 0
      //       ? FloatingActionButton(
      //           onPressed: () {
      //             // Get.to(()=>ChattingScreen());
      //             // ChattingScreen().launch(context);
      //           },
      //           backgroundColor: primaryColor,
      //           child: Image.asset(ic_bot,
      //               color: Colors.white, width: 26, height: 26),
      //         )
      //       : SizedBox();
      // }),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
          showSelectedLabels: true,
          enableFeedback: false,
          selectedLabelStyle: secondaryTextStyle(),
          unselectedLabelStyle: secondaryTextStyle(),
          backgroundColor: PaintColor.appBarColor,
          currentIndex: controller.currentIndex.value,
          unselectedItemColor: Colors.grey,
          selectedItemColor: PaintColor.textColor,
          onTap: controller.changeTab,
          items: controller.bottomItemList.map((item) {
            return BottomNavigationBarItem(
              icon: Image.asset(item.iconData ?? "",
                  color: Colors.grey, height: 24),
              activeIcon: Image.asset(item.selectedIconData ?? "",
                  color: PaintColor.textColor, height: 24),
              label: item.labelText ?? "Default",
            );
          }).toList(),
        );
      }),
    );
  }
}
