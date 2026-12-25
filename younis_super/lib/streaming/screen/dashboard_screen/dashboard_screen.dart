import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/screen/dashboard_screen/dashboard_screen_controller.dart';
import 'package:fuodz/streaming/screen/dashboard_screen/widget/build_bottom_bar.dart';
import 'package:fuodz/streaming/screen/home_screen/home_screen.dart';
import 'package:fuodz/streaming/screen/saved_screen/saved_screen.dart';
import 'package:fuodz/streaming/utils/color_res.dart';

class StreamingDashboardScreen extends StatelessWidget {
  const StreamingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StreamingDashboardScreenController();
    return GetBuilder<StreamingDashboardScreenController>(
      init: controller,
      builder: (controller) {
        return Scaffold(
           backgroundColor:PaintColor.appBarColor,
            bottomNavigationBar:
                BuildBottomBar(controller: controller), // Bottom Navigation bar
            body: controller.currentIndex == 0
                ? const HomeScreen()
                : const SavedScreen());
      },
    );
  }
}
