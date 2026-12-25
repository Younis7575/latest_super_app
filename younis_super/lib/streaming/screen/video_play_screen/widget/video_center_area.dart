import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/animate_opacity_widget.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/color_res.dart';

class VideoCenterArea extends StatelessWidget {
  // final PlayerBaseController controller;

  const VideoCenterArea({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlayerBaseController>(
        init: PlayerBaseController(),
        initState: (_) {},
        builder: (controller) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SafeArea(
                right: false,
                child: BrightnessAudioSlider(
                  isOpacity: controller.isVolumeVisible,
                  image: AssetRes.icSound,
                  currentValue: controller.currentVol,
                ),
              ),
              const Spacer(),
              AnimatedOpacityWidget(
                onTap: controller.onBackwardClick,
                isOpacity: controller.isMainTap,
                child: Icon(Icons.arrow_back),
              ),
              const SizedBox(
                width: 40,
              ),
              ValueListenableBuilder(
                valueListenable: controller.videoPlayerController,
                builder: (context, value, child) {
                  return AnimatedOpacityWidget(
                    onTap: controller.onPlayPause,
                    isOpacity: controller.isMainTap,
                    isPlayPause: true,
                    child: Image.asset(
                      controller.videoPlayerController.value.isPlaying
                          ? AssetRes.icPause
                          : AssetRes.icPlay,
                      height: 65,
                      width: 65,
                    ),
                  );
                },
              ),
              const SizedBox(
                width: 40,
              ),
              AnimatedOpacityWidget(
                onTap: controller.onForwardClick,
                isOpacity: controller.isMainTap,
                child: Icon(Icons.forward_10_outlined)
              ),
              const Spacer(),
            ],
          );
        });
  }
}

class BrightnessAudioSlider extends StatelessWidget {
  final double currentValue;
  final bool isOpacity;
  final String image;

  const BrightnessAudioSlider(
      {super.key,
      required this.currentValue,
      required this.isOpacity,
      required this.image});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isOpacity ? 1 : 0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            image,
            color: ColorRes.white,
            height: 25,
            width: 25,
          ),
          const SizedBox(
            height: 10,
          ),
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: Get.height / 3.7,
                width: 5.1,
                decoration: BoxDecoration(
                  color: ColorRes.cottonSeed.withOpacity(0.5),
                ),
              ),
              Container(
                height: (currentValue * (Get.height / 3.7)) / 1,
                width: 5.1,
                decoration: BoxDecoration(
                  color: ColorRes.white,
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 10,
                      color: ColorRes.white,
                    )
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
