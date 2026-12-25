import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class CategoryDescriptionSheet extends StatelessWidget {
  final String? title;
  final String? description;

  const CategoryDescriptionSheet(
      {super.key, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
      child: Container(
        height: MediaQuery.of(context).size.height / 2,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title ?? '',
                  style: Theme.of(Get.context!).textTheme.titleLarge?.copyWith(
                        fontFamily: FontRes.semiBold,
                        fontSize: 22,
                      ),
                ),
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Icon(
                    Icons.close_rounded,
                    size: 22,
                    color: AppColor.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  description ?? '',
                  style:   TextStyle(
                     color: Theme.of(context).textTheme.bodyMedium!.color,
                      fontFamily: FontRes.regular,
                      fontSize: 14),
                  textAlign: TextAlign.left,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
