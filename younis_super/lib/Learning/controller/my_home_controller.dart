import 'package:get/get.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Learning/utils/const_dimensions.dart';
import 'package:fuodz/Learning/utils/route/route_constant.dart';

class MyHomeController extends GetxController {
  // Observable list to track image clicks
  List<bool> isImageClicked = List.generate(8, (index) => false).obs;

  void toggleImageClick(int index) {
    isImageClicked[index] = !isImageClicked[index];
    update(); // Use update() to refresh UI
  }

  void navigateToRoute(String route) {
    Future.delayed(const Duration(milliseconds: 300), () {
      Get.toNamed(route);
    });
  }
}
