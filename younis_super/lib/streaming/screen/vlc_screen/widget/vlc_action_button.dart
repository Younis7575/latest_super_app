import 'package:flutter/material.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/movie_series_slider.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class VlcActionButton extends StatelessWidget {
  final Function(bool) onActionButtonCallBack;
  final Function(bool) onPortrait;
  final Function() onLandScape;
  final Function() onAudioPlaying;
  final bool isActionButtonVisible;
  final VlcPlayerController controller;
  final bool isFullScreen;
  final bool isAudioPlay;

  const VlcActionButton(
      {super.key,
      required this.onActionButtonCallBack,
      required this.isActionButtonVisible,
      required this.controller,
      required this.onPortrait,
      required this.onAudioPlaying,
      required this.isFullScreen,
      required this.onLandScape,
      required this.isAudioPlay});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (isActionButtonVisible) {
          onActionButtonCallBack(false);
        } else {
          onActionButtonCallBack(true);
        }
      },
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, child) {
          if (controller.value.position.inSeconds ==
              controller.value.duration.inSeconds - 1) {
            controller.seekTo(const Duration(seconds: 0));
            controller.pause();
          }
          return AnimatedOpacity(
            opacity: isActionButtonVisible ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: Stack(
              children: [
                Container(
                  color: Colors.black.withOpacity(0.4),
                ),
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                              onPressed: () {
                                if (isActionButtonVisible) {
                                  onPortrait(true);
                                } else {
                                  onActionButtonCallBack(true);
                                }
                              },
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: ColorRes.white,
                              )),
                          const Spacer(),
                          InkWell(
                            onTap: () {
                              if (isActionButtonVisible) {
                                onAudioPlaying();
                              } else {
                                onActionButtonCallBack(true);
                              }
                            },
                            child: SizedBox(
                              height: 28,
                              width: 28,
                              child: Image.asset(
                                isAudioPlay
                                    ? AssetRes.icSound
                                    : AssetRes.icMuteSound,
                                color: ColorRes.white,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 15,
                          ),
                          InkWell(
                            onTap: () {
                              if (isActionButtonVisible) {
                                if (!isFullScreen) {
                                  onLandScape();
                                } else {
                                  onPortrait(false);
                                }
                              }
                            },
                            child: Container(
                              height: 30,
                              width: 30,
                              padding: const EdgeInsets.all(5),
                              child: Icon(Icons.fullscreen)
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              if (isActionButtonVisible) {
                                if (controller.value.position.inSeconds >
                                    skipVideoCount) {
                                  controller.seekTo(Duration(
                                      seconds: (controller
                                              .value.position.inSeconds) -
                                          skipVideoCount));
                                }
                              } else {
                                onActionButtonCallBack(true);
                              }
                            },
                            child:Icon(Icons.arrow_back),
                          ),
                          const SizedBox(
                            width: 35,
                          ),
                          InkWell(
                            onTap: () async {
                              if (isActionButtonVisible) {
                                if (controller.value.isPlaying == true) {
                                  controller.pause();
                                } else {
                                  controller.play();
                                }
                              } else {
                                onActionButtonCallBack(true);
                              }
                            },
                            child: Image.asset(
                              controller.value.isPlaying
                                  ? AssetRes.icPause
                                  : AssetRes.icPlay,
                              height: 75,
                              width: 75,
                            ),
                          ),
                          const SizedBox(
                            width: 35,
                          ),
                          InkWell(
                            onTap: () {
                              if (isActionButtonVisible) {
                                if ((controller.value.position.inSeconds -
                                            controller.value.duration.inSeconds)
                                        .abs() >
                                    skipVideoCount) {
                                  controller.seekTo(Duration(
                                      seconds: (controller
                                              .value.position.inSeconds) +
                                          skipVideoCount));
                                }
                              } else {
                                onActionButtonCallBack(true);
                              }
                            },
                            child: Icon(Icons.forward_10_outlined)
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          MovieSeriesSlider(
                            onTrekPadChange: (p0) {
                              if (isActionButtonVisible) {
                                controller.seekTo(
                                  Duration(
                                    microseconds: p0.toInt(),
                                  ),
                                );
                              } else {
                                onActionButtonCallBack(true);
                              }
                            },
                            onChangeStart: (p0) {
                              controller.pause();
                            },
                            onChangeEnd: (p0) {
                              controller.play();
                            },
                            value: controller.value.position.inMicroseconds
                                .toDouble(),
                            maxValue: controller.value.duration.inMicroseconds
                                .toDouble(),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                    CommonFun.printDuration(
                                        controller.value.position),
                                    style: const TextStyle(
                                      fontFamily: FontRes.medium,
                                      color: ColorRes.cloud,
                                    )),
                                Text(
                                  CommonFun.printDuration(
                                      controller.value.duration),
                                  style: const TextStyle(
                                    fontFamily: FontRes.medium,
                                    color: ColorRes.cloud,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
