import 'dart:convert';
import 'package:fuodz/bike_rental/model/mybookhistory_modal.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/mybookingdetail_screen.dart';
import 'package:fuodz/bike_rental/screen/mypurchases/mypurchases_screen.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/bike_rental/utils/Dark_lightmode.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; 



class MyBookingController extends GetxController {
  RxBool isLoading = true.obs;
  MyBookingHistoryModal? myBookingHistoryModal;
  MyBookingHistoryModal? myBookingHistoryModal1;

  var id;
  var currencies;

  Future<void> fetchBookingHistory(String uid, String status) async {
    Map body = {
      "uid": uid,
      "status": status,
    };
    try {
      var response = await http.post(Uri.parse(Config.baseUrl + Config.myBookHistory),
          body: jsonEncode(body),
          headers: {
            'Content-Type': 'application/json',
          });

      if (response.statusCode == 200) {
        if (status == 'Booked') {
          myBookingHistoryModal = myBookingHistoryModalFromJson(response.body);
        } else {
          myBookingHistoryModal1 = myBookingHistoryModalFromJson(response.body);
        }
        isLoading.value = false;
      }
    } catch (e) {
      isLoading.value = false;
      print("Error fetching booking history: $e");
    }
  }

  Future<void> getvalidate(String uid) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    id = uid == "0" ? "0" : jsonDecode(sharedPreferences.getString('UserLogin')!);
    currencies = uid == "0" ? "0" : jsonDecode(sharedPreferences.getString('bannerData')!);

    await fetchBookingHistory(uid == "0" ? "0" : id['id'], 'Booked');
    await fetchBookingHistory(uid == "0" ? "0" : id['id'], 'Past');
  }
}
