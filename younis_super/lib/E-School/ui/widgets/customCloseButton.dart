import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';

class CustomCloseButton extends StatelessWidget {
  final Function onTapCloseButton;
  const CustomCloseButton({Key? key, required this.onTapCloseButton})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(5.0),
      onTap: () {
        onTapCloseButton();
      },
      child: Container(
        decoration: ShapeDecoration(shape: CutBorder(side: BorderSide(color: Theme.of(context).colorScheme.secondary), cut: 9)),
        width: 25,
        height: 25,
        child: Icon(
          Icons.close,
          size: 20,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ),
    );
  }
}
