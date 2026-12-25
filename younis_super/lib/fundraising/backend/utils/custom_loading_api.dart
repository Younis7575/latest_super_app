import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class CustomLoadingAPI extends StatelessWidget {
  CustomLoadingAPI({
    Key? key,
   this.color,
  }) : super(key: key);

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return  
        Center(
          child: CircularProgressIndicator(
            color:PaintColor.PaintBlue 
          ),
        );
     
  }
}
