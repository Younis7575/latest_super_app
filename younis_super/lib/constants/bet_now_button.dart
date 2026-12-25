import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';

class BetNowButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final icon ;

  const BetNowButton({
    Key? key,
    this.icon,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Container(
        width: 80,
        height: 30,
        child: SuperButton(
                        title: text, 
                         onPressed: onPressed,
                        ),
      ), 
    );
  }
}

