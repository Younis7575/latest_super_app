import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:fuodz/streaming/utils/color_res.dart';

class HomeActionBtn extends StatelessWidget {
  final IconData iconData; // Change from String image to IconData iconData
  final VoidCallback? onTap;

  const HomeActionBtn({Key? key, required this.iconData, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.zero,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
          child: Container(
            width: 40.0,
            height: 40.0,
            padding: const EdgeInsets.all(12),
            color: ColorRes.white.withOpacity(0.19),
            child: Icon( // Use Icon widget instead of Image.asset
              iconData, // Use iconData instead of image
              color: ColorRes.white,
            ),
          ),
        ),
      ),
    );
  }
}
