import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

showLoadingOverLay({
  required Future<dynamic> Function() asyncFunction,
  String? msg,
}) async {
  await Get.showOverlay(
    asyncFunction: () async {
      try {
        await Future.delayed(const Duration(seconds: 5));
        await asyncFunction();
      } catch (error) {
        Logger().e(error);
        Logger().e(StackTrace.current);
      }
    },
    loadingWidget: Center(
      child: getLoadingIndicator(msg: msg),
    ),
    opacity: 0.7,
    opacityColor: Colors.black,
  );
}


 
Widget getLoadingIndicator({String? msg}) {
  return  
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppColor.primaryColor,
            ),
            if (msg != null) ...[
              SizedBox(
                height: 20.h,
              ),
              Text(
                msg,
                style: Get.theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      );
    
}
