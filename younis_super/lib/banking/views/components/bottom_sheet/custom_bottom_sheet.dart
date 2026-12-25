import 'package:flutter/material.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class CustomBottomSheet {
  final Widget child;
  final Color backgroundColor;
  final bool isNeedMargin;
  final VoidCallback? voidCallback;

  const CustomBottomSheet(
      {required this.child,
      this.isNeedMargin = true,
      this.voidCallback,
      this.backgroundColor = MyColor.colorWhite});

  void customBottomSheet(BuildContext context) {
    showModalBottomSheet(
        isScrollControlled: true,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        context: context,
        builder: (BuildContext context) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: AnimatedPadding(
                padding: MediaQuery.of(context).viewInsets,
                duration: const Duration(milliseconds: 100),
                curve: Curves.decelerate,
                child: Container(
                  width: MediaQuery.of(context).size.height,
                  margin: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * .12),
                  padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.space20,
                      horizontal: Dimensions.space15),
                  decoration: BoxDecoration(
                      color: AppColor.primaryColor,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(
                              Dimensions.defaultBorderRadius * 4))),
                  child: child,
                ),
              ),
            )).then((value) {
      voidCallback;
    });
  }
}
