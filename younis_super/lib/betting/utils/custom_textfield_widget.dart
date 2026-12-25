import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_textfield.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../constants/app_text_styles.dart';

class CustomTextFieldWidget extends StatelessWidget {
  CustomTextFieldWidget(
      {Key? key,
      required this.labelText,
      required this.hintText,
      required this.textEditingController,
      required this.textFieldType})
      : super(key: key);

  String labelText;
  String hintText;
  TextEditingController textEditingController;
  TextFieldType textFieldType;

  @override
  Widget build(BuildContext context) {
    return  CustomOutline(
      child: AppTextField(
        textFieldType: textFieldType,
        controller: textEditingController,
        isValidationRequired: true,
        errorThisFieldRequired: 'This field is required',
        textStyle:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        decoration: InputDecoration(
          floatingLabelAlignment: FloatingLabelAlignment.start,
          floatingLabelBehavior: FloatingLabelBehavior.never,
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          // border: const OutlineInputBorder(borderSide: BorderSide.none),
          // focusedBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.zero
          // ),
          // enabledBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.zero
          // ),
          // errorBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.zero
          // ),
          hintText: hintText,
          hintStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
          labelText: labelText,
          labelStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
    );
  }
}
