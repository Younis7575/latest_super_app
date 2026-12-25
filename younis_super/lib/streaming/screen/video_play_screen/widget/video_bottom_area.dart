import 'package:flutter/material.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/movie_series_slider.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/animate_opacity_widget.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class VideoBottomArea extends StatelessWidget {
  final PlayerBaseController controller;

  const VideoBottomArea({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacityWidget(
      onTap: () {},
      isOpacity: controller.isMainTap,
      child: ValueListenableBuilder(
        valueListenable: controller.videoPlayerController,
        builder: (context, value, child) {
          return Column(
            children: [
              MovieSeriesSlider(
                onTrekPadChange: (p0) {
                  controller.videoPlayerController.seekTo(
                    Duration(
                      microseconds: p0.toInt(),
                    ),
                  );
                },
                onChangeEnd: (p0) {
                  controller.videoPlayerController.play();
                },
                onChangeStart: (p0) {
                  controller.videoPlayerController.pause();
                },
                value: controller
                    .videoPlayerController.value.position.inMicroseconds
                    .toDouble(),
                maxValue: controller
                    .videoPlayerController.value.duration.inMicroseconds
                    .toDouble(),
              ),
              AnimatedOpacityWidget(
                isOpacity: controller.isMainTap,
                onTap: () {},
                child: Container(
                  margin: const EdgeInsets.only(
                      right: 15, left: 15, bottom: 20, top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        CommonFun.printDuration(
                            controller.videoPlayerController.value.position),
                        style: const TextStyle(
                          fontFamily: FontRes.semiBold,
                          color: ColorRes.cloud,
                        ),
                      ),
                      Text(
                        CommonFun.printDuration(
                            controller.videoPlayerController.value.duration),
                        style: const TextStyle(
                          fontFamily: FontRes.medium,
                          color: ColorRes.mountainMist,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
