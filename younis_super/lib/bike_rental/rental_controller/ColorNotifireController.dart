import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

class ColorNotifireController extends GetxController {
  var isDark = false.obs;

  // Initialize the dark mode state from SharedPreferences
  @override
  void onInit() {
    getDarkModePreviousState();
    super.onInit();
  }

  // Method to toggle dark mode and save the state
  void setIsDark(bool value) {
    isDark(value);
    saveDarkModeState(value);
  }

  // Save the dark mode state to SharedPreferences
  Future<void> saveDarkModeState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("setIsDark", value);
  }

  // Retrieve the dark mode state from SharedPreferences
  Future<void> getDarkModePreviousState() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousState = prefs.getBool("setIsDark");
    if (previousState == null) {
      setIsDark(false);
    } else {
      setIsDark(previousState);
    }
  }

  // Get background color based on the dark mode state
  Color getBackgroundColor() {
    return Colors.black;
  }

  // Get the appropriate color for text or icons based on dark mode
  Color getTextColor() {
    return Colors.white;
  }

  // Get border color based on dark mode
  Color getBorderColor() {
    return Colors.white24;
  }
}
