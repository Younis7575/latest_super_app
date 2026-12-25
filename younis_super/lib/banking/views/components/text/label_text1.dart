import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/views/components/row_item/form_row.dart';

class LabelText1 extends StatelessWidget {
  final String text;
  final TextAlign? textAlign;
  final bool required;

  const LabelText1(
      {Key? key, required this.text, this.textAlign, this.required = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return required
        ? FormRow(label: text.tr, isRequired: true)
        : Text(
            text.tr,
            textAlign: textAlign,
            style: AppTextStyle.head7TextStyle(context)
          );
  }
}
