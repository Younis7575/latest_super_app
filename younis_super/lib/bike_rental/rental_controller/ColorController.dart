import 'package:get/get.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

class ColorController extends GetxController {
  Color _bgColor = Colors.black;
  Color _textColor = Colors.white;

  Color get getbgcolor => _bgColor;
  Color get getwhiteblackcolor => _textColor;

  void setThemeColor(Color bgColor, Color textColor) {
    _bgColor = bgColor;
    _textColor = textColor;
    update(); // Notify listeners about the change
  }
}
