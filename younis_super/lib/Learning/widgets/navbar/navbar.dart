

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Learning/controller/learning_index_controller.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart'; 

class BottomNavBar extends StatelessWidget {
  final PageController pageController;

  const BottomNavBar({
    Key? key,
    required this.pageController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final IndexController indexController = Get.put(IndexController());

    return Obx(() {
      return NavigationBar(
        backgroundColor: PaintColor.appBarColor,
        selectedIndex: indexController.currentIndex.value,
        onDestinationSelected: (index) {
          // Animate to the selected page
          pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          indexController.changeIndex(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: "Explore",
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_rounded),
            label: "Favorite",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_rounded),
            label: "About",
          ),
        ],
      );
    });
  }
}
