import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Learning/controller/LearningBottomNavController.dart';
import 'package:fuodz/Learning/pages/home.dart';
import 'package:fuodz/Learning/pages/modules/occupation.dart'; 
import 'package:fuodz/Learning/pages/modules/planets.dart';
import 'package:fuodz/Learning/pages/modules/seasons.dart';
import 'package:fuodz/Learning/pages/modules/shapes.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/Learning/pages/explore/explore.dart';

class LearningBottomNavigationBar extends StatefulWidget {
  const LearningBottomNavigationBar(this.vendorType, {Key? key})
      : super(key: key);

  final VendorType vendorType;
  @override
  State<LearningBottomNavigationBar> createState() =>
      _LearningBottomNavigationBarState();
}

class _LearningBottomNavigationBarState
    extends State<LearningBottomNavigationBar> {
  final LearningBottomNavController controller =
      Get.put(LearningBottomNavController());

  final List<Widget> screens = [
    MyHomePage(),
    ExplorePage(),
    OccupationPage(),
    SeasonsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.appBarColor,
      body: Obx(() => screens[controller.currentIndex.value]),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeIndex,
            selectedItemColor: PaintColor.iconColor2,
            unselectedItemColor: Colors.grey,
            items: [
              BottomNavigationBarItem(
                backgroundColor: PaintColor.appBarColor,
                icon: Icon(Icons.home),
                label: 'Home',
                activeIcon: Icon(Icons.home_filled),
              ),
              BottomNavigationBarItem(
                backgroundColor: PaintColor.appBarColor,
                icon: Icon(Icons.explore),
                label: 'Explore',
                activeIcon: Icon(Icons.explore),
              ),
              BottomNavigationBarItem(
                backgroundColor: PaintColor.appBarColor,
                icon: Icon(Icons.work),
                label: 'Occupation',
                activeIcon: Icon(Icons.work),
              ),
              BottomNavigationBarItem(
                backgroundColor: PaintColor.appBarColor,
                icon: Icon(Icons.solar_power),
                label: 'Seasons',
                activeIcon: Icon(Icons.solar_power),
              ),
            ],
          )),
    );
  }
}

class ScreenOne extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Home Screen'),
    );
  }
}

class ScreenTwo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Search Screen'),
    );
  }
}

class ScreenThree extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Notifications Screen'),
    );
  }
}

class ScreenFour extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Profile Screen'),
    );
  }
}
