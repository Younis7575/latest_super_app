import 'package:flutter/material.dart';
import 'package:fuodz/streaming/screen/dashboard_screen/dashboard_screen_controller.dart';
import 'package:fuodz/streaming/screen/dashboard_screen/widget/custom_animated_bottom_bar.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class BuildBottomBar extends StatelessWidget {
  final StreamingDashboardScreenController controller;
  const BuildBottomBar({super.key, required this.controller});


  @override
  Widget build(BuildContext context) {
    return CustomAnimatedBottomBar(
      containerHeight: 65,
      selectedIndex: controller.currentIndex,
      onItemSelected: controller.onItemSelected,
      
      items: [
        BottomNavyBarItem(
           
            image: Image.asset(gifpath.home2, height: 30,width: 25, color: Colors.white),
            title: 'Home'),
        BottomNavyBarItem(
            image: Image.asset(gifpath.saveas, height: 30,width: 25, color: Colors.white),
            title: ' Bookmark'),
      ],
    );
  }
}
