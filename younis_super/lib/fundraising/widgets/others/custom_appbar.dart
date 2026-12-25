// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/dimensions.dart';
import '../buttons/back_button.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  final Size preferredSize;
  final EdgeInsetsGeometry? padding;
  final String title;
  final bool centerTitle;
  final bool alwaysShowBackButton;
  CustomAppBar(
    this.title, {
    Key? key,
    this.centerTitle = true,
    this.alwaysShowBackButton = true,
    this.padding,
  })  : preferredSize = const Size.fromHeight(50.0),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: alwaysShowBackButton == true ? BackButtonWidget() : Container(),
      title: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Text(
          title,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
      ),
      centerTitle: centerTitle,
      elevation: 0,
     backgroundColor: PaintColor.appBarColor,
      automaticallyImplyLeading: false,
    );
  }
}
