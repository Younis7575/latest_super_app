import 'package:flutter/material.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class DurationBox extends StatelessWidget {
  final String time;
  final double marginHorizontal;
  final double marginVertical;
  final Color color;
  final Color? textColor;

  const DurationBox(
      {super.key,
      required this.time,
      this.marginHorizontal = 0,
      this.marginVertical = 0,
      this.color = ColorRes.black,
      this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: marginHorizontal, vertical: marginVertical),
      decoration: BoxDecoration(
        color: color,

        // borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
      child: Text(
        time,
        style: TextStyle(
          color: textColor ?? ColorRes.cloud,
          letterSpacing: 0.2,
          fontFamily: FontRes.semiBold,
          fontSize: 12,
        ),
      ),
    );
  }
}
