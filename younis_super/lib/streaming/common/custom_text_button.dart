import 'package:flutter/material.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class CustomTextButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final double radius;
  final double height;
  final double fontSize;
  final EdgeInsets? margin;

  const CustomTextButton(
      {super.key,
      required this.title,
      required this.onTap,
      this.radius = 10,
      this.height = 55,
      this.fontSize = 20,
      this.margin});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: margin ?? EdgeInsets.zero,
        width: MediaQuery.of(context).size.width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ColorRes.bamboo,
        ),
        child: Text(
          title,
          style: TextStyle(
              color: ColorRes.white,
              fontSize: fontSize,
              fontFamily: FontRes.medium),
        ),
      ),
    );
  }
}
