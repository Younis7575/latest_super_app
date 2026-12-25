import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/constants/ui_data/ui_textfield.dart';

class AuthTextFormFieldWidget extends StatelessWidget {
  final String hintText;
  final Color prefixIconColor;
  final IconData prefixIconData; // Changed type to IconData
  final String? errorText;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String> validator;

  AuthTextFormFieldWidget({
    Key? key, // Added key parameter
    required this.hintText,
    required this.prefixIconColor,
    required this.prefixIconData, // Changed parameter name and type
    required this.controller,
    this.onChanged,
    required this.validator,
    this.errorText,
  }) : super(key: key); // Passing key to super constructor

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;

    Color prefixIconColor;
    if (brightness == Brightness.light) {
      // Light mode: icon color is black
      prefixIconColor = Theme.of(context).primaryColor;
    } else {
      // Dark mode: icon color is white
      prefixIconColor = Colors.white; // Changed to white color
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomPaint( 
        painter: CustomSuperForm(),
        child: TextFormField(
          style: TextStyle(fontSize: 16), // Adjusted text style
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
              hintText: hintText,
              errorText: errorText,
              hintStyle: TextStyle(fontSize: 16,color: PaintColor.textColor), // Adjusted text style
              contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              isDense: true,
              prefixIcon: Container(
                padding: const EdgeInsets.all(10),
                height: 20,
                child: Icon(
                  // Changed to Icon widget
                  prefixIconData, // Passing IconData instead of AssetImage
                  color: prefixIconColor,
                  size: 20,
                ),
              ),
               border: InputBorder.none,
           
            ),
          validator: validator,
        ),
      ),
    );
  }
}

class AuthPasswordFormFieldWidget extends StatelessWidget {
  final String hintText;
  final Color prefixIconColor;
  final IconData prefixIconData; // Change type from String to IconData
  final String? errorText;
  final Widget? suffixIcon;
  final bool? obsecureText;
  final TextEditingController controller;
  final VoidCallback suffixIconOnTap;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String> validator;

  AuthPasswordFormFieldWidget({
    Key? key, // Added Key? key parameter
    required this.hintText,
    required this.prefixIconColor,
    required this.prefixIconData, // Changed from prefixIcon to prefixIconData
    required this.controller,
    this.onChanged,
    required this.validator,
    this.suffixIcon,
    required this.suffixIconOnTap,
    this.obsecureText,
    this.errorText,
  }) : super(key: key); // Passed key to super constructor

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;

    Color prefixIconColor;
    if (brightness == Brightness.light) {
      prefixIconColor = Theme.of(context).primaryColor;
    } else {
      prefixIconColor = AppColor.shimmerBaseColor;
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomPaint( 
        painter: CustomSuperForm(),
        child: TextFormField(
          style: TextStyle(color:  PaintColor.textColor),
          controller: controller,
          onChanged: onChanged,
          obscureText: obsecureText!,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: errorText,
            hintStyle: TextStyle(color: PaintColor.textColor),
            labelStyle: TextStyle(color: PaintColor.textColor),
            errorStyle: TextStyle(color: PaintColor.textColor),
            contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            isDense: true,
            prefixIcon: Container(
              padding: const EdgeInsets.all(10),
              height: 20,
              child: Icon(
                // Changed from ImageIcon to Icon
                prefixIconData, // Changed from prefixIcon to prefixIconData
                color: prefixIconColor,
                size: 20,
              ),
            ),
            suffixIcon: InkWell(onTap: suffixIconOnTap, child: suffixIcon),
            border: InputBorder.none,
      
          ),
          validator: validator,
        ),
      ),
    );
  }
}
