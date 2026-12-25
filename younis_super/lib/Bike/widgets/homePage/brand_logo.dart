

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

Padding buildBrandLogo(Widget image, Size size, String name) {
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: size.width * 0.03,
    ),
    child: SizedBox(
      height: size.width * 0.31, 
      width: size.width * 0.31,
      child: CutCard(
        painter: HomeCard(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            image,
            const SizedBox(height: 4), 
            Center(
              child: Text(
                name,
                style: TextStyle(
                  color: PaintColor.textColor, 
                  fontSize: 10,   
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
