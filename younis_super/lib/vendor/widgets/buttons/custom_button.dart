import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class CustomButton extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final double? iconSize;
  final Widget? child;
  final TextStyle? titleStyle;
  final Function? onPressed;
  final OutlinedBorder? shape;
  final bool isFixedHeight;
  final double? height;
  final bool loading;
  final double shapeRadius;
  final Color? color;
  final Color? iconColor;
  final double? elevation;

  const CustomButton({
    this.title,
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
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // A button with words gets a height for a finger, unless the page says otherwise.
    return  Container(
      constraints: BoxConstraints(
        minHeight: this.height ?? (this.title != null ? 42 : 0),
      ),
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
      child: GestureDetector(
        // The whole button can be pressed, not only the words on it.
        behavior: HitTestBehavior.opaque,
        // style: ElevatedButton.styleFrom( 
        //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero)),
        onTap: (this.loading || this.onPressed == null)
            ? null
            : () {
                FocusScope.of(context).requestFocus(new FocusNode());
                this.onPressed!();
              },
        child: this.loading
            ? BusyIndicator(color: Colors.white)
            : this.child ??
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    this.icon != null
                        ? Icon(this.icon,
                                color: this.iconColor ?? Colors.white,
                                size: this.iconSize ?? 20,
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
                    this.title != null
                        ? Center(
                            // as high as the words, else it fills the whole page
                            heightFactor: 1,
                            child: Text(
                            "${this.title}",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)))
                        : UiSpacer.emptySpace(),
                  ],
                ),
      ),
    );
  }
}
