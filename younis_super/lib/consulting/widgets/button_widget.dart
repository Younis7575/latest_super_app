import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';

class ButtonWidgetOne extends StatelessWidget {
  final VoidCallback onTap;
  final Color buttonColor;
  final String buttonText;
  final TextStyle buttonTextStyle;
  final double borderRadius;

  const ButtonWidgetOne({
    super.key,
    required this.onTap,
    required this.buttonText,
    required this.buttonTextStyle,
    required this.borderRadius,
    required this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 300,
        height: 60,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SuperButton(
                          title:  buttonText,
                          onPressed:  onTap,
                        )
          // CustomPaint(
          //   painter: CustomSuperBTN(),
          //   child: InkWell(
          //     onTap: onTap,
          //     child: Center(
          //       child: Text(
          //         buttonText,
          //         style: TextStyle(
          //             color: Theme.of(context).textTheme.bodyLarge!.color,
          //             fontSize: 10),
          //       ),
          //     ),
          //   ),
          // ),
        ),
      ),
    );
  }
}

class ButtonWidgetTwo extends StatelessWidget {
  final VoidCallback onTap;
  final Gradient buttonColor;
  final String buttonText, buttonIcon;
  final TextStyle buttonTextStyle;
  final double borderRadius;
  final double iconHeight;

  const ButtonWidgetTwo({
    super.key,
    required this.onTap,
    required this.buttonText,
    required this.buttonTextStyle,
    required this.borderRadius,
    required this.buttonColor,
    required this.buttonIcon,
    required this.iconHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      width: 300,
      child: SuperButton(
                          title:  buttonText,
                          onPressed:  onTap,
                        )
      // CustomPaint(
      //   painter: CustomSuperBTN(),
      //   child: InkWell(
      //     onTap: onTap,
      //     child: Row(
      //       mainAxisAlignment: MainAxisAlignment.center,
      //       mainAxisSize: MainAxisSize.min,
      //       children: [
      //         Image.asset(
      //           buttonIcon,
      //           height: iconHeight,
      //         ),
      //         const SizedBox(width: 4),
      //         Text(
      //           buttonText,
      //           style: TextStyle(
      //               color: Theme.of(context).textTheme.bodyLarge!.color,
      //               fontSize: 10),
      //         ),
      //       ],
      //     ),
      //   ),
      // ),
    );
  }
}

class ButtonWidgetThree extends StatelessWidget {
  final VoidCallback onTap;
  final String buttonText, buttonIcon;
  final double iconHeight;
  const ButtonWidgetThree({
    super.key,
    required this.onTap,
    required this.buttonText,
    required this.buttonIcon,
    required this.iconHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      width: 300,
      child:  SuperButton(
                          title:  buttonText,
                          onPressed:  onTap,
                        )
      // CustomPaint(
      //   painter: CustomSuperBTN(),
      //   child: InkWell(
      //     onTap: onTap,
      //     child: Row(
      //       mainAxisAlignment: MainAxisAlignment.center,
      //       mainAxisSize: MainAxisSize.min,
      //       children: [
      //         Image.asset(
      //           buttonIcon,
      //           height: iconHeight,
      //         ),
      //         SizedBox(width: 6.0),
      //         Text(
      //           buttonText,
      //           // "Login Via Google",
      //           style:
      //               TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color, fontSize: 10),
      //         )
      //       ],
      //     ),
      //   ),
      // ),
    );
  }
}
