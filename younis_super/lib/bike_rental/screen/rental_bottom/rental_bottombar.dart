import 'package:flutter/material.dart';
import 'package:fuodz/bike_rental/screen/bottombar/explore_screen.dart';
import 'package:fuodz/bike_rental/screen/rental_bottom/rental_bottom_controller.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart'; 
import 'package:fuodz/client/models/vendor_type.dart';  
import 'package:fuodz/bike_rental/screen/bottombar/favorite_screen.dart';

import 'package:fuodz/bike_rental/controller/favorite_controller.dart';



class RentalBottomBarScreen extends StatefulWidget {
    const RentalBottomBarScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<RentalBottomBarScreen> createState() => _RentalBottomBarScreenState();
}

class _RentalBottomBarScreenState extends State<RentalBottomBarScreen> {
  // Get.lazyPut(() => FavoriteController());
  // Get the BottomNavigationController
  final RentalBottomController controller = Get.put(RentalBottomController());
    final FavoriteController favoriteController = Get.put(FavoriteController());
  

  // List<Widget> myChilders = [
  //   HomeScreen(),
  //   ExploreScreen(),
  //   FavoriteScreen(),
  //   // ProfileScreen(),
  // ];

  // Screens list
  final List<Widget> screens = [
    RHomeScreen(),
    ExploreScreen(),
    FavoriteScreen(),
    RProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      // appBar: AppBar(title: Text('Bottom Navigation Example')),
      body: Obx(() => screens[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          backgroundColor: PaintColor.appBarColor,
          currentIndex: controller.selectedIndex.value,
          selectedItemColor: PaintColor.NeonSelect,
          unselectedItemColor: PaintColor.textColor,
          
          onTap: controller.changeIndex,
          items: const [
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.production_quantity_limits),
              label: 'Diet',
            ),
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.gif_box),
              label: 'Product',
            ),
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.work),
              label: 'Progress',
            ),
          ],
        ),
      ),
    );
  }
}

 



class RHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple Flutter Screen'),
      ),
      body: Center(
        child: Text(
          'Home',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

class RDietScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple Flutter Screen'),
      ),
      body: Center(
        child: Text(
          'Home',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

class RProgressScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple Flutter Screen'),
      ),
      body: Center(
        child: Text(
          'Home',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}



class RProductScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple Flutter Screen'),
      ),
      body: Center(
        child: Text(
          'Home',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}