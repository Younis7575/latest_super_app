import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';

class CustomElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final icon;

  const CustomElevatedButton({
    Key? key,
    this.icon,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.0),
      child: SuperButton(
        title: text,
        onPressed: onPressed,
      ),
    );
  }
}
