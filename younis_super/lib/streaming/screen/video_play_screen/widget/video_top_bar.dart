import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/animate_opacity_widget.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class VideoTopBar extends StatelessWidget {
  final PlayerBaseController controller;

  const VideoTopBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedOpacityWidget(
          onTap: () {
            SystemChrome.setPreferredOrientations([
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
            ]).then((value) {
              Get.back();
            });
          },
          isOpacity: controller.isMainTap,
          child: const Icon(
            Icons.arrow_back_rounded,
            color: ColorRes.white,
            size: 30,
          ),
        ),
        const SizedBox(width: 20),
        AnimatedOpacityWidget(
          onTap: () {},
          isOpacity: controller.isMainTap,
          child: const SizedBox(height: 30, width: 30),
        ),
        Expanded(
          child: AnimatedOpacityWidget(
            isOpacity: controller.isMainTap,
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width / 1.5,
              alignment: Alignment.center,
              child: Text(
                controller.title,
                style: const TextStyle(
                  fontFamily: FontRes.semiBold,
                  color: ColorRes.cloud,
                  fontSize: 18,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        AnimatedOpacityWidget(
          onTap: controller.onAudioBtnClick,
          isOpacity: controller.isMainTap,
          child: Image.asset(
            controller.isAudioPlay ? AssetRes.icSound : AssetRes.icMuteSound,
            height: 30,
            width: 30,
          ),
        ),
        const SizedBox(width: 20),
        AnimatedOpacityWidget(
          onTap: () {
            SystemChrome.setPreferredOrientations([
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
            ]).then((value) {
              Get.back();
            });
          },
          isOpacity: controller.isMainTap,
          child: Container(
            height: 30,
            width: 30,
            padding: const EdgeInsets.all(4),
            child: Icon(Icons.fullscreen)
          ),
        ),
      ],
    );
  }
}
