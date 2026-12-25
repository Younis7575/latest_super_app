import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/modules/category_screen/controllers/category_screen_controller.dart';
import 'package:fuodz/betting/app/modules/dashboard_screen/controllers/dashboard_screen_controller.dart';
import 'package:fuodz/betting/app/modules/myBetScreen/mybet_controller.dart';
import 'package:fuodz/betting/app/modules/my_bet_screen/controllers/my_bet_screen_controller.dart';
import 'package:fuodz/betting/app/modules/news_screen/controllers/news_screen_controller.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class HomeView extends GetView<HomeController> {
  HomeView({Key? key}) : super(key: key);
  final logic = Get.find<HomeController>();
  

  @override
  Widget build(BuildContext context) {  
        Get.put(DashboardScreenController());
        Get.put(CategoryScreenController());
        Get.put(MyBetScreenController());
        Get.put(NewsScreenController());
    Brightness brightness = Theme.of(context).brightness;

    Color selectedTextColor = brightness == Brightness.light
        ? Theme.of(context).primaryColor
        : AppColor.shimmerBaseColor;
    Color unselectedTextColor =
        brightness == Brightness.light ? Colors.white54 : Colors.white70;
    Color selectedIconColor = PaintColor.iconColor2;
    Color unselectedIconColor =
        brightness == Brightness.light ? Colors.white54 : Colors.white60;

    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          backgroundColor: PaintColor.appBarColor,
          currentIndex: logic.currentIndex.value,
          onTap: (int i) => logic.currentIndex(i),
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedItemColor: selectedTextColor,
          unselectedItemColor: unselectedTextColor,
          items: [
            BottomNavigationBarItem(
                icon: Image.asset(
                    gifpath.home1,
                    height: 30,width: 30,
                    color: logic.currentIndex.value == 0
                        ?selectedIconColor
                        :unselectedIconColor),
                label: 'Home',
                
                ),
            BottomNavigationBarItem(
                icon: Image.asset(
                    gifpath.whistle,
                    height: 30,width: 30,
                    color: logic.currentIndex.value == 1
                       ? selectedIconColor
                        :unselectedIconColor),
                label: 'Sports'),
            BottomNavigationBarItem(
                icon: Image.asset(
                    gifpath.bet,
                    height: 30,width: 30,
                    color: logic.currentIndex.value == 2
                    ? selectedIconColor
                        :unselectedIconColor),
                label: 'My Bet'),
            BottomNavigationBarItem(
                icon: Image.asset(
                    gifpath.globe,
                    height: 30,width: 30,
                    color: logic.currentIndex.value == 3
                       ? selectedIconColor
                        :unselectedIconColor),
                label: 'News'),
          ],
        );
      }),
      body: Obx(() {
        return logic.widgetList.elementAt(logic.currentIndex.value);
      }),
    );
  }
}
