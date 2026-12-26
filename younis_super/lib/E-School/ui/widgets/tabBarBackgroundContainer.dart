import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';

class TabBarBackgroundContainer extends StatelessWidget {
  final BoxConstraints boxConstraints;
  const TabBarBackgroundContainer({Key? key, required this.boxConstraints})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: ShapeDecoration(shape: CutBorder(side: BorderSide(color: Colors.white), cut: 16)),
      margin: EdgeInsets.only(
          left: boxConstraints.maxWidth * (0.1),
          right: boxConstraints.maxWidth * (0.1),
          top: boxConstraints.maxHeight * (0.125),),
      height: boxConstraints.maxHeight * (0.325),
      width: boxConstraints.maxWidth * (0.375),
      child: Container(
        decoration: ShapeDecoration(color: Theme.of(context).scaffoldBackgroundColor, shape: CutBorder(cut: 9)),
      ),
    );
  }
}
