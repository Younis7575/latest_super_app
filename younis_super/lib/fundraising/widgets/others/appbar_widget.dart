import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../buttons/back_button.dart';

class AppBarWidget extends AppBar {
  final String text;

  final VoidCallback? onTap;
  final List<Widget>? actions;
  AppBarWidget({
    required this.text,
    this.onTap,
    this.actions,
    super.key,
  }) : super(
            title: Text(
              text,
              style: GoogleFonts.nunito(
                color: CustomColor.primaryTextColor,
                fontSize: Dimensions.extraLargeTextSize,
                fontWeight: FontWeight.w600,
              ),
            ),
            elevation: 0,
            backgroundColor: CustomColor.whiteColor,
            leading: BackButtonWidget(),
            actions: actions);
}
