import 'package:flutter/material.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextCapitalization? textCapitalization;
  final TextInputType? keyboardType;
  final bool autofocus;
  final TextEditingController controller;
  final bool obscureText;
  final FocusNode focusNode;

  const CustomTextField(
      {super.key,
      required this.hintText,
      this.textCapitalization,
      this.keyboardType,
      this.autofocus = false,
      required this.controller,
      this.obscureText = false,
      required this.focusNode});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                const BorderSide(color: ColorRes.transparent, width: 0.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                const BorderSide(color: ColorRes.transparent, width: 0.0),
          ),
          enabledBorder: OutlineInputBorder(
              borderSide:
                  const BorderSide(color: ColorRes.transparent, width: 0.0),
              borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Theme.of(context).cardTheme.color,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          hintText: hintText,
          hintStyle: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontFamily: FontRes.regular, fontSize: 17),
        ),
        textCapitalization: textCapitalization ?? TextCapitalization.none,
        keyboardType: keyboardType,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontFamily: FontRes.regular, fontSize: 17),
        cursorColor: ColorRes.pastelOrange,
        autofocus: autofocus,
        obscureText: obscureText,
      ),
    );
  }
}
