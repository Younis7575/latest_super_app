// class DonateHistory {
//   final String img, title, date, amount,subTitle;
  


//   DonateHistory({
//     required this.img,
//     required this.title,
//     required this.date,
//     required this.amount, 
//     required  this.subTitle,
//   });
// }

import 'package:flutter/material.dart';

class DonateHistory {
  final IconData icon; // Use IconData to represent the Flutter icon
  final String title;
  final String date;
  final String amount;
  final String subTitle;

  DonateHistory({
    required this.icon,
    required this.title,
    required this.date,
    required this.amount,
    required this.subTitle,
  });
}

