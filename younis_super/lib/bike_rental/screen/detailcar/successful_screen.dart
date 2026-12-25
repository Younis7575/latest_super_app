 
import 'package:fuodz/bike_rental/screen/mypurchases/mypurchases_screen.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart'; 

class ColorController extends GetxController {
  // Use observable properties for color management
  var isDark = false.obs;
  var bgColor = Colors.white.obs;
  var whiteBlackColor = Colors.black.obs;
  var greyColor = Colors.grey.obs;

  // Function to fetch and set the previous dark mode state
  getDarkModePreviousState() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousState = prefs.getBool("setIsDark");
    if (previousState == null) {
      isDark.value = false;
    } else {
      isDark.value = previousState;
    }
    updateColors(); // Update the colors based on the dark mode state
  }

  void updateColors() {
    bgColor.value = isDark.value ? Colors.black : Colors.white;
    whiteBlackColor.value = isDark.value ? Colors.white : Colors.black;
    greyColor.value = Colors.grey; // Adjust if necessary for dark mode
  }

  // Function to change dark mode state
  toggleDarkMode() {
    isDark.value = !isDark.value;
    updateColors();
    saveDarkModeState(); // Persist state
  }

  // Function to save dark mode state
  saveDarkModeState() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("setIsDark", isDark.value);
  }
}

class SuccessfulScreen extends StatefulWidget {
  const SuccessfulScreen({super.key});

  @override
  State<SuccessfulScreen> createState() => _SuccessfulScreenState();
}

class _SuccessfulScreenState extends State<SuccessfulScreen> {
  final ColorController colorController = Get.put(ColorController());

  @override
  void initState() {
    colorController.getDarkModePreviousState();
    bookId();
    super.initState();
  }

  var Id;
  bookId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Id = prefs.getString('id');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorController.bgColor.value,
      bottomNavigationBar: Container(
        height: 100,
        width: Get.width,
        decoration: BoxDecoration(
          color: colorController.bgColor.value,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                  backgroundColor: onbordingBlue,
                  fixedSize: Size(Get.width, 56),
                ),
                onPressed: () {
                  Get.to(const MyPurchasesScreen());
                },
                child: Text(
                  'View My Booking'.tr,
                  style: const TextStyle(fontSize: 15, color: Colors.white, fontFamily: FontFamily.europaBold),
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: colorController.bgColor.value,
        elevation: 0,
        centerTitle: true,
        leading: InkWell(
          onTap: () {
            // Get.offAll(const BottomBarScreen());
          },
          child: Icon(Icons.arrow_back, color: colorController.whiteBlackColor.value),
        ),
        title: Text(
          "Payment".tr,
          style: TextStyle(fontSize: 15, color: colorController.whiteBlackColor.value, fontFamily: FontFamily.europaBold),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              margin: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: onbordingBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 70),
            ),
            Text(
              "Payment Successful!".tr,
              style: TextStyle(fontSize: 20, color: colorController.whiteBlackColor.value, fontFamily: FontFamily.europaBold),
            ),
            SizedBox(height: Get.height / 50),
            Text(
              "Your Car Successfully Booked.\nYou can check your booking on the menu Profile.".tr,
              style: TextStyle(color: colorController.greyColor.value, fontFamily: FontFamily.europaWoff),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
