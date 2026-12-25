import 'package:fuodz/Interior_Design/data/interior_api.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Interior_Design/screens/inerior_dashboard.dart';
import 'package:fuodz/Interior_Design/screens/interior_category.dart';
import 'package:fuodz/Interior_Design/screens/sample_design.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
 

class InteriorBottomNavScreen extends StatefulWidget {
   const InteriorBottomNavScreen(this.vendorType, {Key? key}) : super(key: key);
  final VendorType vendorType;
  @override
  _InteriorBottomNavScreenState createState() => _InteriorBottomNavScreenState();
}

class _InteriorBottomNavScreenState extends State<InteriorBottomNavScreen> {
  int _selectedIndex = 0;

  // List of screens to navigate to
  final List<Widget> _screens = [
    InteriorDashboardScreen(),
    InteriorCategoryScreen(),
    InteriorDesignSample(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    InteriorApi.load();
  }

  // Function to handle bottom navigation tap
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.appBarColor,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: PaintColor.appBarColor,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.white,// Selected item color
        unselectedItemColor: Colors.grey, // Unselected item color
        items: const [
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Icon(Icons.design_services),
            label: 'Category',
          ),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Icon(Icons.favorite),
            label: 'Design',
          ), 
        ],
      ),
    );
  }
}

// Sample screen widgets
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Home Screen'));
  }
}

class DesignScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Design Screen'));
  }
}

class FavoritesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Favorites Screen'));
  }
}

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Profile Screen'));
  }
}
