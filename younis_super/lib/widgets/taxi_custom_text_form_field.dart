import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:velocity_x/velocity_x.dart';

import '../constants/ui_data/custom_super_formfield.dart';

class TaxiCustomTextFormField extends StatelessWidget {
  const TaxiCustomTextFormField({
    required this.hintText,
    required this.focusNode,
    required this.controller,
    required this.onChanged,
    this.clear = false,
    Key? key,
  }) : super(key: key);
  final String hintText;
  final FocusNode focusNode;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final bool clear;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CustomSuperForm(),
      child: TextFormField(
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: PaintColor.textColor,),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12),
          suffix: clear
              ? Icon(
                  Icons.close,
                  color: PaintColor.textColor,
                ).onInkTap(() {
                  controller.clear();
                })
              : null,
        ),
        autofocus: false,
        maxLines: 1,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
      )
          .box
          .clip(Clip.antiAlias)
          // .border(
          //   color:
          //       focusNode.hasFocus ? AppColor.primaryColor : AppColor.primaryColor,
          //   width: 1.5,
          // )
          .make(),
    );
  }
}
