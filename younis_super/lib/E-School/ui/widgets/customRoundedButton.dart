import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';

class CustomRoundedButton extends StatelessWidget {
  final String? buttonTitle;
  final double? height;
  final double widthPercentage;
  final Function? onTap;
  final Color backgroundColor;
  final TextAlign? textAlign;
  final double? radius;
  final Color? shadowColor;
  final bool showBorder;
  final Color? borderColor;
  final Color? titleColor;
  final double? textSize;
  final FontWeight? fontWeight;
  final double? elevation;
  final Widget? child;

  //if child pass then button title will be ignored
  const CustomRoundedButton({
    Key? key,
    required this.widthPercentage,
    required this.backgroundColor,
    this.textAlign,
    this.borderColor,
    this.elevation,
    required this.buttonTitle,
    this.onTap,
    this.radius,
    this.shadowColor,
    this.child,
    required this.showBorder,
    this.height,
    this.titleColor,
    this.fontWeight,
    this.textSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // A main button is the green one of the whole app.
    final main = backgroundColor == Theme.of(context).colorScheme.primary;
    return Material(
      shadowColor: shadowColor ?? Colors.black54,
      elevation: elevation ?? 0.0,
      color: main ? SuperLook.green : backgroundColor,
      shape: const CutBorder(cut: 9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap as void Function()?,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15.0), //
          alignment: Alignment.center,
          height: height ?? 55.0,
          decoration: ShapeDecoration(
              shape: CutBorder(
                  side: showBorder ? BorderSide(color: borderColor ?? SuperLook.line) : BorderSide.none, cut: 9)),
          width: MediaQuery.of(context).size.width * widthPercentage,
          child: child ??
              Text(
                "$buttonTitle",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: textAlign,
                style: TextStyle(
                    fontSize: textSize ?? 18.0,
                    color:
                        main ? Colors.black : titleColor ?? Colors.white,
                    fontWeight: fontWeight ?? FontWeight.normal,),
              ),
        ),
      ),
    );
  }
}
