import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class CustomButton extends StatelessWidget {
  final String? title;
  final Color? titleColor;
  final IconData? icon;
  final double? iconSize;
  final Widget? child;
  final TextStyle? titleStyle;
  final Function? onPressed;
  final OutlinedBorder? shape;
  final bool isFixedHeight;
  final double? height;
  final bool loading;
  final double? shapeRadius;
  final Color? color;
  final Color? iconColor;
  final double? elevation;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    this.title,
    this.titleColor,
    this.icon,
    this.iconSize,
    this.iconColor,
    this.child,
    this.onPressed,
    this.shape,
    this.isFixedHeight = false,
    this.height,
    this.loading = false,
    this.shapeRadius = Vx.dp4,
    this.color,
    this.titleStyle,
    this.elevation,
    this.padding,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child:  Container(
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
        child: GestureDetector(
        behavior: HitTestBehavior.opaque, // the whole button, not only the words 
          onTap: (this.loading || this.onPressed == null)
              ? null
              : () {
                  //remove focus from any input field
                  FocusScope.of(context).unfocus();
                  this.onPressed!();
                },
          child: this.loading
              ? Center(child: BusyIndicator(color: Colors.white))
              : Container(
                color: PaintColor.tranColor,
                  padding: this.padding,
                  height: this.isFixedHeight ? Vx.dp48 : (this.height ?? Vx.dp48),
                  child: this.child ??
                      Row(
                        // crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          this.icon != null
                              ? Icon(this.icon,
                                      color: this.iconColor ?? Colors.yellow,
                                      size: this.iconSize ?? 14,
                                      textDirection:
                                          translator.activeLocale.languageCode ==
                                                  "ar"
                                              ? TextDirection.rtl
                                              : TextDirection.ltr)
                                  .pOnly(
                                  right:
                                      translator.activeLocale.languageCode == "ar"
                                          ? Vx.dp0
                                          : Vx.dp5,
                                  left:
                                      translator.activeLocale.languageCode != "ar"
                                          ? Vx.dp0
                                          : Vx.dp5,
                                )
                              : UiSpacer.emptySpace(),
                          this.title.isNotEmptyAndNotNull
                              ? Text(
                                  "${this.title}",
                                  textAlign: TextAlign.center,
         
                                  style:TextStyle(color: Colors.black,fontFamily: 'mainFont2')
                                    
                                      
                                ).centered()
                              : UiSpacer.emptySpace(),
                        ],
                      ),
                ),
        ),
      ),
    );
  }
}
