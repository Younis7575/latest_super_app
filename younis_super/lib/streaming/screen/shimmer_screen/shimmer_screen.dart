import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerScreen extends StatelessWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;
  final Widget? child;

  const ShimmerScreen.rectangular(
      {super.key,
      this.width = 0,
      this.height = 0,
      required this.shapeBorder,
      this.child});

  const ShimmerScreen.circular(
      {super.key,
      this.width = 0,
      this.height = 0,
      this.shapeBorder = const CircleBorder(),
      this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.transparent,
      highlightColor:Color(0xff232323),
      child: child ??
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              // color: Color(0xffE0E0E0),
            ),
          ),
    );
  }
}
