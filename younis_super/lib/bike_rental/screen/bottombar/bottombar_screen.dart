// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, no_leading_underscores_for_local_identifiers, avoid_print, prefer_typing_uninitialized_variables
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'dart:async';
import 'dart:convert';
import 'package:fuodz/bike_rental/screen/bottombar/carinfo_screeen.dart';
import 'package:fuodz/bike_rental/screen/bottombar/favorite_screen.dart';
import 'package:fuodz/bike_rental/screen/bottombar/home_screen.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart'; 
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../../controller/location_controller.dart';
import '../../model/homeData_modal.dart';
import '../../utils/App_content.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'explore_screen.dart';

 
class ColorNotifier extends GetxController {
  var isDark = false.obs;
  var bgColor = Colors.black.obs;
  
  Color get getbgcolor => isDark.value ? Colors.black : bgColor.value;
  
  set setIsDark(bool value) {
    isDark.value = value;
    bgColor.value = Colors.black;
  }
}

class CarRentalBottomBarScreen extends StatefulWidget {
  final String? userType;
  const CarRentalBottomBarScreen(this.vendorType, {Key? key, this.userType}) : super(key: key);
  
  final VendorType vendorType;

  @override
  State<CarRentalBottomBarScreen> createState() => _CarRentalBottomBarScreenState();
}

class _CarRentalBottomBarScreenState extends State<CarRentalBottomBarScreen> {
  int currentIndex = 0;
  List<Widget> myChildren = [
    HomeScreen(), 
    ExploreScreen(),
    FavoriteScreen(),
    // ProfileScreen(),
  ];

  final ColorNotifier notifire = Get.put(ColorNotifier());
  final LocationController lController = Get.put(LocationController());
  
  late HomeBanner banner;
  bool load = true;
  
  final DateRangePickerController _controller = DateRangePickerController();
  TextEditingController locationController = TextEditingController();

  bool? isLogin;
  var loId;
  var loName;
  var id;

  @override
  void initState() {
    super.initState();
    getDarkModePreviousState();
    setLocal();
    
    final DateTime today = DateTime.now();
    _controller.selectedRange = PickerDateRange(today, today.add(Duration(days: 3)));
    lController.dController = DateRangePickerController();
    
 
  }

  getDarkModePreviousState() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousState = prefs.getBool("setIsDark");
    // notifire.setIsDark = previousState ?? false;
  }

  locationSave() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    loName = _prefs.getString('location');
  }

  Future<void> homeBanner(uid, dId) async {
    try {
      List<Location> locations = await locationFromAddress(loName.toString());
      double latitude = locations[0].latitude;
      double longitude = locations[0].longitude;

      Map body = {
        "uid": uid,
        "lats": latitude,
        "longs": longitude,
        "cityid": dId,
      };

      var response = await http.post(Uri.parse(Config.baseUrl + Config.homeData), body: jsonEncode(body), headers: {
        'Content-Type': 'application/json',
      });

      if (response.statusCode == 200) {
        SharedPreferences shared = await SharedPreferences.getInstance();
        shared.setString('lats', latitude.toString());
        shared.setString('longs', longitude.toString());
        banner = homeBannerFromJson(response.body);
        load = false;
        setState(() {});
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> setLocal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    id = jsonDecode(prefs.getString('UserLogin')!);
    loName = prefs.getString('locationName');
    loId = prefs.getString('lId');
    homeBanner(id['id'], loId);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: SuperLook.green,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor:  PaintColor.bgColor,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: load || banner.showAddCar == "0"
            ? SizedBox()
            : FloatingActionButton(
                heroTag: null,
                elevation: 0,
                backgroundColor: SuperLook.raised,
                onPressed: () {
                  Get.to(CarInfoScreen());
                },
                child: Icon(Icons.add, size: 30),
              ),
        bottomNavigationBar: load || banner.showAddCar == "0"
            ? BottomNavigationBar(
                backgroundColor:  PaintColor.appBarColor,
                type: BottomNavigationBarType.fixed, 
                elevation: 0,
                selectedLabelStyle: const TextStyle(color: PaintColor.NeonSelect, fontFamily: FontFamily.europaBold, fontSize: 12),
                fixedColor: Colors.white,
                unselectedLabelStyle: const TextStyle(color: Color.fromARGB(255, 194, 41, 41),fontFamily: FontFamily.europaWoff),
                currentIndex: currentIndex,
                landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
                showSelectedLabels: true,
                showUnselectedLabels: true,
                items: [
                  BottomNavigationBarItem(
                    icon: Image.asset("assets/homeBold.png", color: greyScale1, height: MediaQuery.of(context).size.height / 35),
                    activeIcon: Image.asset("assets/homeBold.png", color: onbordingBlue, height: MediaQuery.of(context).size.height / 35),
                    label: 'Home'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: Image.asset("assets/location-pin.png", color: greyScale1, height: MediaQuery.of(context).size.height / 35),
                    activeIcon: Image.asset("assets/location-pin.png", color: onbordingBlue, height: MediaQuery.of(context).size.height / 35),
                    label: 'Explore'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: Image.asset("assets/fevoriteBold.png", color: greyScale1, height: MediaQuery.of(context).size.height / 35),
                    activeIcon: Image.asset("assets/fevoriteBold.png", color: onbordingBlue, height: MediaQuery.of(context).size.height / 35),
                    label: 'Favorites'.tr,
                  ),
                  // BottomNavigationBarItem(
                  //   icon: Image.asset("assets/profileBold.png", color: greyScale1, height: MediaQuery.of(context).size.height / 35),
                  //   activeIcon: Image.asset("assets/profileBold.png", color: onbordingBlue, height: MediaQuery.of(context).size.height / 35),
                  //   label: 'Profile'.tr,
                  // ),
                ],
                onTap: (value) {
                  setState(() {
                    currentIndex = value;
                  });
                },
              )
            : BottomAppBar(
                elevation: 0,
                color: PaintColor.appBarColor,
                notchMargin: 8,
                clipBehavior: Clip.antiAlias,
                shape: const CircularNotchedRectangle(),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      buildBottomNavItem(0, Appcontent.home, 'Home'.tr),
                      buildBottomNavItem(1, Appcontent.explore, 'Explore'.tr),
                      const SizedBox(width: 15),
                      buildBottomNavItem(2, Appcontent.bfavorite, 'Favorites'.tr),
                      buildBottomNavItem(3, Appcontent.bProfile, 'Profile'.tr),
                    ],
                  ),
                ),
              ),
        body: myChildren[currentIndex < myChildren.length ? currentIndex : 0],
      ),
    );
  }

  Widget buildBottomNavItem(int index, String iconPath, String label) {
    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            iconPath,
            height: 24,
            width: 24,
            color: currentIndex == index ? onbordingBlue : greyScale1,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontFamily: FontFamily.europaWoff,
              color: currentIndex == index ? onbordingBlue : greyScale1,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    setLocal();
  }
}
