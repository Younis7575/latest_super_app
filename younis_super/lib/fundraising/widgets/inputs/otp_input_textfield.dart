import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';

class OtpInputTextFieldWidget extends StatelessWidget {
  const OtpInputTextFieldWidget({Key? key, required this.controller})
      : super(key: key);

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return PinCodeTextField(
      controller: controller,
      appContext: context,
      cursorColor: CustomColor.primaryColor,
      length: 6,
      obscureText: false,
      keyboardType: TextInputType.number,
      textStyle: const TextStyle(color: CustomColor.primaryColor),
      animationType: AnimationType.fade,
      pinTheme: PinTheme(
        shape: PinCodeFieldShape.box,
        borderRadius: BorderRadius.circular(Dimensions.radius),
        selectedColor: CustomColor.borderColor,
        activeColor: CustomColor.primaryColor,
        inactiveColor: CustomColor.borderColor,
        fieldHeight: 50,
        fieldWidth: 48,
        activeFillColor: CustomColor.transparent,
        borderWidth: 1,
      ),
      onChanged: (String value) {},
    );
  }
}
