import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:velocity_x/velocity_x.dart';

class MenuItem extends StatelessWidget {
  MenuItem({
    this.title,
    this.child,
    this.divider = true,
    this.topDivider = false,
    this.suffix,
    this.onPressed,
    this.img,
    Key? key,
  }) : super(key: key);

  final String? title;
  final Widget? child;
  final bool divider;
  final bool topDivider;
  final Widget? suffix;
  final Function? onPressed;
  final String? img;

  @override
  Widget build(BuildContext context) {
    return CustomOutline(
      child: Container(
        width: 300,
        height: 55,
        color: Colors.transparent,
        child: MaterialButton(
          onPressed: onPressed != null ? () => onPressed!() : null,
          // elevation: 0.6,
          // color: context.theme.cardColor,
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: HStack(
            [
              //
              CustomVisibilty(
                visible: img != null,
                child: HStack(
                  [
                    //
                    Padding(
                      padding: const EdgeInsets.only(left: 30),
                      child: Image.asset(
                        img ?? "",
                        height: 45,
                        width: 30,
                      ),
                    ),
                    // SizedBox(width: 5,),
                    UiSpacer.horizontalSpace(),
                  ],
                ),
              ),

              (child ?? "$title".text.lg.white.make()).expand(),
              //
              suffix ??
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                  ),
            ],
          ),
        ).pOnly(bottom: Vx.dp5),
      ),
    );
  }
}
