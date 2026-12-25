import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/screen/search_screen/search_screen.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PaintColor.appBarColor,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          Image.asset(gifpath.shoot, height: 30, width: 25,
            color: AppColor.primaryColor,
          ),
          Text(
            appName.toUpperCase(),
            style: TextStyle(color:Theme.of(context).appBarTheme.backgroundColor,fontSize: 22),
          ),
          const Spacer(),
          InkWell(
            onTap: () {
              Get.to(() => const SearchScreen());
            },
            child: Image.asset(gifpath.search1, height: 30, width: 25,
              color: AppColor.primaryColor,
            )
          ),
          const SizedBox(
            width: 10,
          ),
          InkWell(
            onTap: () {
              Get.back();
            },
            child:  Image.asset(gifpath.home2,height: 30,width: 25,
            color: AppColor.primaryColor,
          )
          ),
        ],
      ),
    );
  }
}
