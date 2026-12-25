import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Image.asset(
        AssetRes.splashCircle2,
        width: double.infinity,
        height: Get.height / 2,
        fit: BoxFit.cover,
      ),
    );
  }
}
