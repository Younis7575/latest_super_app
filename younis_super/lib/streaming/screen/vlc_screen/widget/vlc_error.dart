import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class VlcError extends StatelessWidget {
  const VlcError({super.key});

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
        Container(
          width: double.infinity,
          color: ColorRes.black,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning),
              const SizedBox(
                height: 10,
              ),
              Text(
                'Video can\'t played',
                style: const TextStyle(
                  fontFamily: FontRes.semiBold,
                  color: ColorRes.white,
                ),
              )
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }
}
