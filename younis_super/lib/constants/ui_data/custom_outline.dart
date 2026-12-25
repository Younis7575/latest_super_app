import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_super_card.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class CustomOutline extends StatelessWidget {
  final Widget child;


  CustomOutline({required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
    size: Size(150,150), 
    painter: CustomSuperForm(),
      child: Container(
        decoration: BoxDecoration( 
          color: Colors.transparent
          // border: Border.all(color:Colors.green, width: 0.2),
        ),
        child: child,
      ),
    );
  }
}
