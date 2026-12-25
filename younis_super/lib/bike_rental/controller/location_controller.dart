
import 'dart:convert';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:autocomplete_textfield/autocomplete_textfield.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; 
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../model/citylist_modal.dart';
import '../utils/App_content.dart';
import '../utils/Colors.dart';
import '../utils/Dark_lightmode.dart';
import '../utils/fontfameli_model.dart';





class ColorController extends GetxController {
  Rx<Color> bgcolor = Colors.white.obs; // Example of default color
  Rx<Color> whiteblackcolor = Colors.black.obs;
  Rx<Color> blackwhitecolor = Colors.white.obs;
  Rx<Color> greycolor = Colors.grey.obs;

  // Add your color toggling logic here
  void toggleTheme(bool isDarkMode) {
    bgcolor.value = isDarkMode ? Colors.black : Colors.white;
    whiteblackcolor.value = isDarkMode ? Colors.white : Colors.black;
    blackwhitecolor.value = isDarkMode ? Colors.black : Colors.white;
    greycolor.value = isDarkMode ? Colors.grey : Colors.grey.shade700;
  }
}

class LocationController extends GetxController {
  late DateRangePickerController dController;
  DateTime? sdate;
  DateTime? edate;

  TextEditingController locationController = TextEditingController();

  CityList? cities;
  bool isLoading = true;
  final _formKey = GlobalKey<FormState>();

  final ColorController colorController = Get.put(ColorController());

  Future cityList() async {
    try {
      var response = await http.post(Uri.parse(Config.baseUrl + Config.city), headers: {
        'Content-Type': 'application/json',
      });
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body.toString());
        cities = cityListFromJson(response.body);
        isLoading = false;
        update();
        return data;
      } else {}
    } catch (e) {}
  }

  var dId;
  var id;

  setLocal() async {
    SharedPreferences lName = await SharedPreferences.getInstance();
    lName.setString('location', locationController.text);
    id = jsonDecode(lName.getString('UserLogin')!);
    dId = lName.getString('lId');
    homeBanner(id['id'], dId);
    update();
  }

  Future homeBanner(uid, cityId) async {
    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
    List<Location> locations = await locationFromAddress(locationController.text);
    double latitude = locations[0].latitude;
    double longitude = locations[0].longitude;
    print('Latitude --> $latitude Longitude --> $longitude Position --> $position');
    Map body = {
      "uid": uid,
      "lats": locations[0].latitude,
      "longs": locations[0].longitude,
      "cityid": cityId,
    };
    try {
      var response = await http.post(Uri.parse(Config.baseUrl + Config.homeData), body: jsonEncode(body), headers: {
        'Content-Type': 'application/json',
      });
      if (response.statusCode == 200) {
        SharedPreferences shared = await SharedPreferences.getInstance();
        shared.setString('lats', locations[0].latitude.toString());
        shared.setString('longs', locations[0].longitude.toString());
      } else {}
    } catch (e) {}
  }

  String dropId = "";

  GlobalKey<AutoCompleteTextFieldState<dynamic>> key1 = GlobalKey();

  Future<dynamic> commonBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      enableDrag: false,
      isDismissible: false,
      isScrollControlled: true,
      backgroundColor: colorController.bgcolor.value,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
      context: context,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height / 1.2,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: PopScope(
              canPop: false,
              child: Scaffold(
                backgroundColor: colorController.bgcolor.value,
                body: SingleChildScrollView(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height / 1.2,
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(() => Text("Find Available Car".tr,
                                style: TextStyle(
                                    fontFamily: FontFamily.europaBold,
                                    color: colorController.whiteblackcolor.value,
                                    fontSize: 18))),
                            Text('Select trip date'.tr,
                                style: TextStyle(
                                    fontFamily: FontFamily.europaBold,
                                    color: colorController.whiteblackcolor.value,
                                    fontSize: 18)),
                            StatefulBuilder(
                              builder: (context, setState) {
                                return Column(
                                  children: [
                                    Container(
                                      width: Get.width,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(13),
                                        border: Border.all(
                                            color: Colors.grey.withOpacity(0.4)),
                                      ),
                                      child: SfDateRangePicker(
                                        enablePastDates: false,
                                        rangeSelectionColor: onbordingBlue.withOpacity(0.15),
                                        rangeTextStyle: TextStyle(
                                            color: colorController.whiteblackcolor.value),
                                        yearCellStyle: DateRangePickerYearCellStyle(
                                            textStyle: TextStyle(color: colorController.whiteblackcolor.value, fontSize: 15)),
                                        endRangeSelectionColor: onbordingBlue,
                                        startRangeSelectionColor: onbordingBlue,
                                        selectionMode: DateRangePickerSelectionMode.range,
                                        monthCellStyle: DateRangePickerMonthCellStyle(
                                          disabledDatesTextStyle: TextStyle(
                                              color: colorController.greycolor.value),
                                          todayCellDecoration: BoxDecoration(
                                            border: Border.all(color: onbordingBlue),
                                            shape: BoxShape.circle,
                                          ),
                                          blackoutDateTextStyle: const TextStyle(color: Colors.grey),
                                          textStyle: TextStyle(
                                              color: colorController.whiteblackcolor.value),
                                        ),
                                        headerStyle: DateRangePickerHeaderStyle(
                                            textStyle: TextStyle(
                                                color: colorController.whiteblackcolor.value,
                                                fontFamily: FontFamily.europaWoff)),
                                        todayHighlightColor: colorController.whiteblackcolor.value,
                                        onSelectionChanged: (dateRangePickerSelectionChangedArgs) {
                                          setState(() {
                                            sdate = dateRangePickerSelectionChangedArgs.value.startDate;
                                            edate = dateRangePickerSelectionChangedArgs.value.endDate;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Pickup and Return date logic remains the same
                                  ],
                                );
                              },
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50)),
                                backgroundColor: onbordingBlue,
                                fixedSize: Size(Get.width, 50),
                              ),
                              onPressed: () async {
                                if (locationController.text.isEmpty &&
                                    sdate == null &&
                                    edate == null) {
                                  Fluttertoast.showToast(
                                      msg: "You haven't selected dates.".tr);
                                } else if (locationController.text.isEmpty) {
                                  Fluttertoast.showToast(
                                      msg: "You haven't Enter Location".tr);
                                } else if (sdate == null) {
                                  Fluttertoast.showToast(
                                      msg: "You haven't selected a pickup date.".tr);
                                } else if (edate == null) {
                                  Fluttertoast.showToast(
                                      msg: "You haven't selected a drop date.".tr);
                                } else {
                                  try {
                                    List<Location> locations = await locationFromAddress(locationController.text);
                                    double latitude = locations[0].latitude;
                                    double longitude = locations[0].longitude;
                                    print('Latitude $latitude == Longitude $longitude');
                                    setLocal();
                                    cityList();
                                    SharedPreferences prefs = await SharedPreferences.getInstance();
                                    prefs.getBool('bottomsheet') ?? true;
                                    update();
                                    Get.back(result: "ssddsds");
                                  } catch (e) {
                                    Fluttertoast.showToast(
                                        msg: "You haven't selected city address".tr);
                                  }
                                }
                              },
                              child: Text('Search'.tr,
                                  style: const TextStyle(
                                      fontFamily: FontFamily.europaBold,
                                      color: Colors.white,
                                      fontSize: 18)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
