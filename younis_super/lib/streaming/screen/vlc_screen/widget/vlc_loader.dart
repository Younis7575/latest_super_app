import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/utils/color_res.dart';

class VlcLoader extends StatelessWidget {
  const VlcLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: ColorRes.white),
          onPressed: () {
            Get.back();
          },
        ),
        const Spacer(),
        const Loader(),
        const Spacer(),
      ],
    );
  }
}
