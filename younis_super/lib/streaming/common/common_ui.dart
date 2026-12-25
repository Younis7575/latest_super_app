import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/simple_gradient.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class DividerCommon extends StatelessWidget {
  final double dividerHeight;
  final double indent;

  const DividerCommon({super.key, this.dividerHeight = 16, this.indent = 0});

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: Theme.of(context).dividerTheme.color,
      height: dividerHeight,
      thickness: 1,
      endIndent: indent,
      indent: indent,
    );
  }
}

class Loader extends StatelessWidget {
  const Loader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        strokeAlign: BorderSide.strokeAlignCenter,
        backgroundColor: PaintColor.bgColor,
      
      ),
    );
  }
}

class CustomUI {
  static void loader() {
    Get.dialog(
      const Loader(),
      barrierColor: ColorRes.transparent,
      barrierDismissible: false,
      transitionCurve: Curves.linear,
      transitionDuration: const Duration(milliseconds: 250),
    );
  }

  static Image errorBuilder(
      context, error, stackTrace, double width, double height) {
    return Image.asset(
      AssetRes.placeholder,
      fit: BoxFit.cover,
      width: width,
      height: height,
    );
  }
}

class EmptyDataWidget extends StatelessWidget {
  final String? title;
  final Widget? widget;

  const EmptyDataWidget({super.key, this.title, this.widget});

  @override
  Widget build(BuildContext context) {
    return Stack(
      
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AssetRes.icNoData,
              width: 150,
              height: 150,
            ),
            GradientText(
              title ?? 'No Data',
              colors: [ColorRes.mountainMist, ColorRes.darkJungleGreen],
              gradientDirection: GradientDirection.ttb,
              style: const TextStyle(
                fontSize: 21.0,
                fontFamily: FontRes.semiBold,
              ),
            ),
          ],
        ),
        widget ?? const SizedBox()
      ],
    );
  }
}
