import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';

class RoundedButton extends StatelessWidget {
  final String text;
  final VoidCallback press;
  final Color color;
  final Color? textColor;
  final double width;
  final double horizontalPadding;
  final double verticalPadding;
  final double cornerRadius;
  final bool isOutlined;
  final Color borderColor;

  const RoundedButton({
    Key? key,
    this.width = 1,
    this.cornerRadius = 0,
    required this.text,
    required this.press,
    this.isOutlined = false,
    this.horizontalPadding = 35,
    this.verticalPadding = 18,
    this.color = MyColor.primaryColor,
    this.textColor = MyColor.colorWhite,
    this.borderColor = MyColor.borderColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return isOutlined
        ? Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: press,
              splashColor: MyColor.transparentColor,
              child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding, vertical: verticalPadding),
                  width: size.width * width,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.zero,
                      color: Colors.transparent),
                  child: Center(
                      child: Text(
                    text.tr,
                    style: AppTextStyle.head7TextStyle(context),
                  ))),
            ),
          )
        : SuperButton(
            title: text.tr,
            onPressed: press,
          );
  }
}
