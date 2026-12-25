import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';

class BorderCard extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget child;
  final EdgeInsets? outerMargin;
  final EdgeInsets inSidePadding;
  final EdgeInsets? borderPadding;
  final bool isCornerRadiusAll;
  final bool isInsideCornerRadiusAll;
  final double? outerCornerRadiusAll;
  final double? insideCornerRadiusAll;

  const BorderCard({
    super.key,
    required this.child,
    this.borderPadding,
    this.inSidePadding = EdgeInsets.zero,
    this.width,
    this.height,
    this.outerMargin,
    this.isCornerRadiusAll = false,
    this.isInsideCornerRadiusAll = false,
    this.outerCornerRadiusAll,
    this.insideCornerRadiusAll,
  });

  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: RectangleCard(), 
      child: Container(
        padding: inSidePadding,
        child: child,
      ),
    );
  }
}
