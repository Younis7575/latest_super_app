import 'package:flutter/material.dart';
import 'package:fuodz/E-School/ui/widgets/schoolIcon.dart';

class SvgButton extends StatelessWidget {
  final Function onTap;
  final Color? buttonColor;
  final String svgIconUrl;

  const SvgButton({
    Key? key,
    required this.onTap,
    this.buttonColor,
    required this.svgIconUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap.call();
      },
      child: Container(
        decoration:
            BoxDecoration(border: Border.all(color: Colors.transparent)),
        height: 25,
        width: 25,
        child: SchoolIcon(
          svgIconUrl,
          color: buttonColor ?? Theme.of(context).scaffoldBackgroundColor,
        ),
      ),
    );
  }
}
