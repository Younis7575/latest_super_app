import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/modules/category_screen/views/category_screen_view.dart';
import 'package:fuodz/betting/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:fuodz/betting/app/modules/my_bet_screen/views/my_bet_screen_view.dart';
import 'package:fuodz/betting/app/modules/news_screen/views/news_screen_view.dart';

class HomeController extends GetxController {
  RxInt currentIndex = 0.obs;
 

  List<Widget> widgetList = [
    const DashboardScreenView(),
    const CategoryScreenView(),
    const MyBetScreenView(),
    const NewsScreenView(),
    // const ProfileScreenView()
  ];
}
