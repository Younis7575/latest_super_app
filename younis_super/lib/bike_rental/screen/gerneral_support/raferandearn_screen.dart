 
import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'dart:convert';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart';
import 'package:fuodz/bike_rental/model/referData_modal.dart';
import 'package:fuodz/bike_rental/utils/App_content.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/common.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart'; 

import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

 
class ColorController extends GetxController {
  var isDarkMode = false.obs;

  Color get getBgColor => isDarkMode.value ? Colors.black : Colors.white;
  Color get getTextColor => isDarkMode.value ? Colors.white : Colors.black;

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
  }
}

// ReferFriendController for managing referral data
class ReferFriendController extends GetxController {
  var packageInfo = Rxn<PackageInfo>();
  var appName = "".obs;
  var packageName = "".obs;

  var userData;
  var currencies;
  var referData = Rxn<ReferData>();
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    getPackageInfo();
    getLocalData();
  }

  void getPackageInfo() async {
    packageInfo.value = await PackageInfo.fromPlatform();
    appName.value = packageInfo.value?.appName ?? '';
    packageName.value = packageInfo.value?.packageName ?? '';
  }

  Future<void> getLocalData() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    userData = jsonDecode(_prefs.getString('UserLogin')!);
    currencies = jsonDecode(_prefs.getString('bannerData')!);

    referAndEarn(Safe.str(userData['id']));
  }

  Future<void> referAndEarn(String uid) async {
    Map body = {'uid': uid};
    try {
      var response = await http.post(Uri.parse('${Config.baseUrl}${Config.raferData}'), body: jsonEncode(body), headers: {
        'Content-Type': 'application/json',
      });

      if (response.statusCode == 200) {
        referData.value = referDataFromJson(response.body);
        isLoading.value = false;
      } else {
        print('Failed to load referral data');
      }
    } catch (e) {
      print(e.toString());
    }
  }
}

class ReferFriendScreen extends StatelessWidget {
  final colorController = Get.put(ColorController());
  final referFriendController = Get.put(ReferFriendController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorController.getBgColor,
      appBar: AppBar(
        backgroundColor: SuperLook.bar,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(
          'Refer a Friend'.tr,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: FontFamily.europaBold,
          ),
        ),
      ),
      body: Obx(() {
        if (referFriendController.isLoading.value) {
          return loader(); // Custom loader function
        } else {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 30),
                Lottie.asset(Appcontent.refer, height: 270, width: 270),
                SizedBox(height: 30),
                SizedBox(
                  height: 50,
                  width: 190,
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Earn'.tr,
                          style: TextStyle(
                            fontSize: 20,
                            color: colorController.getTextColor,
                            fontFamily: FontFamily.europaBold,
                          ),
                        ),
                        TextSpan(
                          text: ' ${referFriendController.currencies['currency']}${referFriendController.referData.value?.signupcredit} ',
                          style: TextStyle(
                            fontSize: 20,
                            color: colorController.getTextColor,
                            fontFamily: FontFamily.europaBold,
                          ),
                        ),
                        TextSpan(
                          text: 'for Each'.tr,
                          style: TextStyle(
                            fontSize: 20,
                            color: colorController.getTextColor,
                            fontFamily: FontFamily.europaBold,
                          ),
                        ),
                        TextSpan(text: ' '),
                        TextSpan(
                          text: 'Friend you refer'.tr,
                          style: TextStyle(
                            fontSize: 20,
                            color: colorController.getTextColor,
                            fontFamily: FontFamily.europaBold,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 30),
                // Continue with the rest of the UI layout
                // Replace all the Provider references with GetX variables
              ],
            ),
          );
        }
      }),
    );
  }
}
