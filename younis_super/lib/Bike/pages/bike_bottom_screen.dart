
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/controller/bike_botttom_controller.dart';
import 'package:fuodz/Bike/pages/add_bike_screen.dart'; 
import 'package:fuodz/Bike/pages/bike_rental_screen.dart';
import 'package:fuodz/Bike/pages/bike_rented_by_me_screen.dart';
import 'package:fuodz/Bike/pages/home_page.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';  
import 'package:fuodz/client/models/vendor_type.dart';

class BileBottomNavScreen extends StatefulWidget {
       const BileBottomNavScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  
  @override
  State<BileBottomNavScreen> createState() => _BileBottomNavScreenState();
}

class _BileBottomNavScreenState extends State<BileBottomNavScreen> {
  final BikeBottomNavController bottomNavController = Get.put(BikeBottomNavController());

  final List<Widget> screens = [
    BileListHomeScreen(),
    AddBikeView(),
    BikeRentalScreen(),
    BikeRentalByMeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.appBarColor,
      body: Obx(() => screens[bottomNavController.selectedIndex.value]),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          backgroundColor: PaintColor.appBarColor,
          currentIndex: bottomNavController.selectedIndex.value,
          onTap: (index) => bottomNavController.changeIndex(index),
          selectedItemColor: PaintColor.textColor,   
          unselectedItemColor: PaintColor.unselectedAppbarTextColor, 
          items: const [
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.add),
              label: 'add',
            ),
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.event_busy),
              label: 'Rent',
            ),
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.event_busy),
              label: 'Rented',
            ),
          ],
        );
      }),
    );
  }
}

 

class Screen1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Screen 1"));
  }
}
 

class Screen2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Screen 2"));
  }
}
 

class Screen3 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Screen 3"));
  }
}
 

class Screen4 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Screen 4"));
  }
}