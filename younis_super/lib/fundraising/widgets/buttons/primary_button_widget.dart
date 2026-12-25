import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';

import '../../../constants/app_colors.dart';
import '../../utils/custom_color.dart';

class PrimaryButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  // final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  const PrimaryButtonWidget({
    Key? key,
    required this.text,
    required this.onPressed,
    // this.backgroundColor = AppColor.primaryColor,
    this.borderColor = CustomColor.transparent,
    this.textColor = CustomColor.whiteColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SuperButton(
                      title: text, 
                      onPressed: onPressed,
                      ), 
    );
  }
}
