import 'package:fuodz/fundraising/utils/custom_color.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomDialog {
  static show(
      {required String title,
      required String subtitle,
      required VoidCallback cancelOnTap,
      required VoidCallback confirmOnTap}) {
    return Get.defaultDialog(
        title: title,
        titleStyle: GoogleFonts.inter(
          fontSize: Dimensions.largeTextSize,
          fontWeight: FontWeight.bold,
          color: CustomColor.primaryTextColor.withOpacity(0.6),
        ),
        content: Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: Dimensions.mediumTextSize * 1.06,
            fontWeight: FontWeight.w500,
            color: CustomColor.primaryTextColor.withOpacity(0.6),
          ),
        ),
        confirm: TextButton(
            onPressed: confirmOnTap,
            child: Container(
              padding: EdgeInsets.all(Dimensions.defaultPaddingSize * 0.2),
              decoration: BoxDecoration(
                  color: CustomColor.redColor,
                  borderRadius: BorderRadius.circular(5)),
              child: Text(
                "Yes",
                style: GoogleFonts.inter(
                  fontSize: Dimensions.mediumTextSize * 1.06,
                  fontWeight: FontWeight.w500,
                  color: CustomColor.whiteColor,
                ),
              ),
            )),
        cancel: TextButton(
            onPressed: cancelOnTap,
            child: Container(
              padding: EdgeInsets.all(Dimensions.defaultPaddingSize * 0.2),
              decoration: BoxDecoration(
                  color: CustomColor.primaryColor,
                  borderRadius: BorderRadius.circular(5)),
              child: Text(
                "No",
                style: GoogleFonts.inter(
                  fontSize: Dimensions.mediumTextSize * 1.06,
                  fontWeight: FontWeight.w500,
                  color: CustomColor.whiteColor,
                ),
              ),
            )),
        radius: 10.0);
  }
}
