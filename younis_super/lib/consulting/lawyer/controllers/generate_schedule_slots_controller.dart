import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GenerateScheduleSlotsController extends GetxController {
  String? emailValidator;
  String? passwordValidator;

  TextEditingController videoCallFeeController = TextEditingController();
  TextEditingController videoCallIntervalController = TextEditingController();
  TextEditingController audioCallFeeController = TextEditingController();
  TextEditingController audioCallIntervalController = TextEditingController();
  TextEditingController liveChatFeeController = TextEditingController();

  bool generateScheduleSlotsLoader = false;
  updateGenerateScheduleSlotsLoader(bool newValue) {
    generateScheduleSlotsLoader = newValue;
    update();
  }
}
