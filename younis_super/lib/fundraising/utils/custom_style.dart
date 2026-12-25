import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'custom_color.dart';
import 'dimensions.dart';

class CustomStyle {
  //onBoard

  static var onboardTitleStyle = GoogleFonts.inter(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.extraLargeTextSize,
    fontWeight: FontWeight.w800,
  );

  //  welcome
  static var welcomeTitleStyle = GoogleFonts.inter(
    color: CustomColor.textColor,
    fontSize: Dimensions.welcomeText * 1.1,
    fontWeight: FontWeight.w800,
  );
  static var onboardAndWelcomeDesStyle = GoogleFonts.inter(
    color: CustomColor.primaryTextColor.withOpacity(0.6),
    fontSize: Dimensions.mediumTextSize,
    fontWeight: FontWeight.w500,
  );
  static var appbarText = GoogleFonts.inter(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.extraLargeTextSize,
    fontWeight: FontWeight.w600,
  );

  static var defaultTitleStyle = GoogleFonts.inter(
    color: CustomColor.textColor,
    fontSize: Dimensions.defaultTextSize,
    fontWeight: FontWeight.w800,
  );
  static var labelTextStyle = GoogleFonts.inter(
    color: CustomColor.textColor,
    fontSize: Dimensions.defaultTextSize,
    fontWeight: FontWeight.w600,
  );
  static var titleStyle = GoogleFonts.inter(
    fontSize: Dimensions.largeTextSize,
    fontWeight: FontWeight.w800,
    color: CustomColor.textColor,
  );
  static var subTitleStyle = GoogleFonts.inter(
    fontSize: Dimensions.largeTextSize,
    fontWeight: FontWeight.w800,
    color: CustomColor.textColor,
  );

  static var inputFieldLabelTextStyle = GoogleFonts.inter(
    fontSize: Dimensions.defaultTextSize,
    fontWeight: FontWeight.w400,
    color: CustomColor.textColor,
  );
  static var inputFieldHintTextStyle = TextStyle(
    fontSize: Dimensions.largeTextSize * 0.9,
    fontWeight: FontWeight.w400,
    color: CustomColor.inputTextHintColor,
  );
  static var inputTextStyle = GoogleFonts.inter(
    fontSize: Dimensions.mediumTextSize,
    fontWeight: FontWeight.w600,
    color: CustomColor.primaryColor,
  );
  static var textFiledHintTextStyle = GoogleFonts.inter(
    fontSize: Dimensions.mediumTextSize,
    fontWeight: FontWeight.w500,
    color: CustomColor.primaryTextColor.withOpacity(0.2),
  );
  static var cardTitle = GoogleFonts.inter(
    fontSize: Dimensions.defaultTextSize,
    fontWeight: FontWeight.w800,
    color: CustomColor.blackColor,
  );

  static var forgotPasswordStyle = GoogleFonts.inter(
    fontSize: Dimensions.extraSmallTextSize,
    fontWeight: FontWeight.w600,
    color: CustomColor.primaryColor,
  );
  static var defaultSubTitleStyle = GoogleFonts.inter(
    color: CustomColor.secondaryColor,
    fontSize: Dimensions.extraSmallTextSize,
    fontWeight: FontWeight.w500,
  );

  static var previewTitle = GoogleFonts.inter(
    fontSize: Dimensions.smallTextSize,
    fontWeight: FontWeight.w500,
    color: CustomColor.textColor.withOpacity(
      0.7,
    ),
  );

  static var previewValue = GoogleFonts.inter(
    fontSize: Dimensions.defaultTextSize,
    fontWeight: FontWeight.w600,
    color: CustomColor.textColor.withOpacity(0.7),
  );
  static var historySubtitle = GoogleFonts.inter(
    color: CustomColor.secondaryColor,
    fontSize: Dimensions.extraSmallestTextSize,
    fontWeight: FontWeight.w500,
  );
  static var policyOrUserAgreementTextStyle = TextStyle(
    fontSize: Dimensions.smallTextSize,
    fontWeight: FontWeight.w600,
    color: CustomColor.primaryColor,
  );
  static var f18w700priText = TextStyle(
    fontSize: Dimensions.smallTextSize,
    fontWeight: FontWeight.w600,
    color: CustomColor.primaryTextColor,
  );
}
