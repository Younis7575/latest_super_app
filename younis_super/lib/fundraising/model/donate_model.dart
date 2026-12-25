// class Donate {
//   final String img, tag, title, subTitle;

//   double goal, raised;

//   Donate({
//     required this.img,
//     required this.tag,
//     required this.title,
//     required this.subTitle,
//     required this.goal,
//     required this.raised,
//   });
// }
import 'package:flutter/material.dart';

class Donate {
  final IconData icon; // Use IconData to represent the Flutter icon
  final String tag;
  final String title;
  final String subTitle;
  final double goal;
  final double raised;

  Donate({
    required this.icon,
    required this.tag,
    required this.title,
    required this.subTitle,
    required this.goal,
    required this.raised,
  });
}

