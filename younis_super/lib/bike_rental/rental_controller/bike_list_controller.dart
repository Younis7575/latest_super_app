import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carousel_slider/carousel_slider.dart'; 
import 'package:fuodz/bike_rental/model/mycarlist_modal.dart';
import 'package:fuodz/bike_rental/utils/App_content.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/common.dart';
import 'package:fuodz/bike_rental/utils/config.dart';

class ListCarController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<MyCarListModal> myCarListModal = <MyCarListModal>[].obs;
  RxList<int> temp = <int>[].obs;
  // CarouselController carouselController = CarouselController();

  @override
  void onInit() {
    getvalidate();
    super.onInit();
  }

  Future<void> listCar(String uId) async {
    Map body = {
      "uid": uId,
    };
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.carList),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        MyCarListModal data = myCarListModalFromJson(response.body);
        myCarListModal.assignAll([data]);
        isLoading.value = false;
        for (int i = 0; i < myCarListModal[0].mycarlist.length; i++) {
          temp.add(0);
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> getvalidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? id = sharedPreferences.getString('UserLogin');
    if (id != null) {
      await listCar(Safe.str(jsonDecode(id)['id']));
    }
  }
}
