import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:velocity_x/velocity_x.dart';

class MenuItem extends StatelessWidget {
  const MenuItem({
    this.title,
    this.child,
    this.divider = true,
    this.topDivider = false,
    this.suffix,
    this.onPressed,
    Key? key,
  }) : super(key: key);

  //
  final String? title;
  final Widget? child;
  final bool divider;
  final bool topDivider;
  final Widget? suffix;
  final Function? onPressed;

  @override
  Widget build(BuildContext context) {
    return  Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline(
         
        child: VStack(
          [ 
            Padding(
              
              padding: EdgeInsets.only(top: 18,left: 25,bottom: 12),
              child: Center(
                child: HStack(
                  [
                    //
                    (child ?? "$title".text.lg.light.make()).expand(),
                    //
                    suffix ??
                        Icon(
                          Icons.arrow_forward,
                          size: 16,
                        ),
                  ],
                ).py12().px8(),
              ),
            ),
            
          
          ],
        ).onInkTap(
          onPressed != null ? () => onPressed!() : null,
        ) ,
      ),
    );
  }
}
