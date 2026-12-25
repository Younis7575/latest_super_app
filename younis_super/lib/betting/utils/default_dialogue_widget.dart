import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';



void showCustomDialogue(
    {required String title,
    required String description,
    required IconData icon,
    required var onPressed,
    required String buttonText}) {
  Get.defaultDialog(
    backgroundColor: PaintColor.bgColor,
    title: '',
    titlePadding: EdgeInsets.zero,
    contentPadding: const EdgeInsets.all(20.0),
    radius: 00,
    content: Column(
      children: [
        const SizedBox(
          height: 20.0,
        ),
        Text(
          title,
        ),
        Padding(
          padding: const EdgeInsets.all(14.0),
          child: Text(
            description,
            textAlign: TextAlign.center,
          ),
        ),
        SuperButton(
                      title: buttonText, 
                      onPressed: onPressed,
                      ), 
      ],
    ),
  );
}
