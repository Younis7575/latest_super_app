import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/common/movie_series_slider.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/screen/video_play_screen/video_play_screen.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/animate_opacity_widget.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerCard extends StatelessWidget {
  final PlayerBaseController controller;

  const VideoPlayerCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    log('controller.videoPlayerController.dataSource ${controller.videoPlayerController.dataSource}');
    return controller.playerLog == PlayerLog.loading
        ? const Center(child: Loader())
        : controller.playerLog == PlayerLog.playing
            ? Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: ColorRes.black,
                  ),
                  SizedBox.expand(
                    child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                            width: controller
                                .videoPlayerController.value.size.width,
                            height: controller
                                .videoPlayerController.value.size.height,
                            child:
                                VideoPlayer(controller.videoPlayerController))),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: ValueListenableBuilder(
                      valueListenable: controller.videoPlayerController,
                      builder: (context, value, child) {
                        return Column(
                          children: [
                            const SizedBox(height: 10),
                            Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              child: Row(
                                children: [
                                  AnimatedOpacityWidget(
                                    onTap: () {
                                      controller.videoPlayerController
                                          .dispose()
                                          .then((value) {
                                        Get.back();
                                      });
                                    },
                                    isOpacity: controller.isMainTap,
                                    child: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: ColorRes.white,
                                    ),
                                  ),
                                  const Spacer(),
                                  AnimatedOpacityWidget(
                                    onTap: controller.onAudioBtnClick,
                                    isOpacity: controller.isMainTap,
                                    child: Image.asset(
                                      controller.isAudioPlay
                                          ? AssetRes.icSound
                                          : AssetRes.icMuteSound,
                                      width: 25,
                                      height: 25,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  AnimatedOpacityWidget(
                                    onTap: () {
                                      Get.to(() => const VideoPlayScreen());
                                    },
                                    isOpacity: controller.isMainTap,
                                    child: Container(
                                      height: 25,
                                      width: 25,
                                      padding: const EdgeInsets.all(2.5),
                                      child: Icon(Icons.fullscreen)
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Spacer(),
                                AnimatedOpacityWidget(
                                  onTap: controller.onBackwardClick,
                                  isOpacity: controller.isMainTap,
                                  child: Icon(Icons.arrow_back),
                                ),
                                const SizedBox(
                                  width: 30,
                                ),
                                AnimatedOpacityWidget(
                                  onTap: controller.onPlayPause,
                                  isOpacity: controller.isMainTap,
                                  isPlayPause: true,
                                  child: Image.asset(
                                    controller.videoPlayerController.value
                                            .isPlaying
                                        ? AssetRes.icPause
                                        : AssetRes.icPlay,
                                    height: 45,
                                    width: 45,
                                  ),
                                ),
                                const SizedBox(
                                  width: 30,
                                ),
                                AnimatedOpacityWidget(
                                  onTap: controller.onForwardClick,
                                  isOpacity: controller.isMainTap,
                                  child: Icon(Icons.arrow_back),
                                ),
                                const Spacer(),
                              ],
                            ),
                            const Spacer(),
                            AnimatedOpacityWidget(
                              isOpacity: controller.isMainTap,
                              onTap: () {},
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 15),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                        CommonFun.printDuration(controller
                                            .videoPlayerController
                                            .value
                                            .position),
                                        style: const TextStyle(
                                          fontFamily: FontRes.semiBold,
                                          color: ColorRes.cloud,
                                        )),
                                    Text(
                                      CommonFun.printDuration(controller
                                          .videoPlayerController
                                          .value
                                          .duration),
                                      style: const TextStyle(
                                        fontFamily: FontRes.medium,
                                        color: ColorRes.mountainMist,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            AnimatedOpacityWidget(
                              isOpacity: controller.isMainTap,
                              onTap: () {},
                              child: MovieSeriesSlider(
                                onTrekPadChange: (p0) {
                                  controller.videoPlayerController.seekTo(
                                    Duration(
                                      microseconds: p0.toInt(),
                                    ),
                                  );
                                },
                                value: controller.videoPlayerController.value
                                    .position.inMicroseconds
                                    .toDouble(),
                                maxValue: controller.videoPlayerController.value
                                    .duration.inMicroseconds
                                    .toDouble(),
                                onChangeStart: (p0) {
                                  controller.videoPlayerController.pause();
                                },
                                onChangeEnd: (p0) {
                                  controller.videoPlayerController.play();
                                },
                              ),
                            ),
                            const SizedBox(
                              height: 7,
                            )
                          ],
                        );
                      },
                    ),
                  ),
                ],
              )
            : controller.playerLog == PlayerLog.error
                ? SizedBox(
                    height: 230,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: IconButton(
                            icon: Icon(Icons.arrow_back_rounded,
                                color: AppColor.shimmerBaseColor),
                            onPressed: () {
                              Get.back();
                            },
                          ),
                        ),
                        Align(
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.warning),
                                const SizedBox(
                                  height: 10,
                                ),
                                Text(
                                  'Video Can\'t play here',
                                  style: TextStyle(
                                    fontFamily: FontRes.semiBold,
                                    color: Colors.red
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(
                    child: Text(
                      'No Data',
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  );
  }
}
