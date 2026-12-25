import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/animate_opacity_widget.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/video_bottom_area.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/video_center_area.dart';
import 'package:fuodz/streaming/screen/video_play_screen/widget/video_top_bar.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:video_player/video_player.dart';

class VideoPlayScreen extends StatelessWidget {
  const VideoPlayScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlayerBaseController>();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [],
    );
    return PopScope(
      onPopInvoked: (didPop) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
      },
      canPop: true,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorRes.black,
        body: GetBuilder<PlayerBaseController>(
          init: controller,
          builder: (controller) {
            return Stack(
              children: [
                SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: controller.videoPlayerController.value.size.width,
                      height:
                          controller.videoPlayerController.value.size.height,
                      child: VideoPlayer(controller.videoPlayerController),
                    ),
                  ),
                ),
                Stack(
                  children: [
                    AnimatedOpacityWidget(
                      isOpacity: controller.isMainTap,
                      onTap: () {},
                      child: Container(
                        height: MediaQuery.of(context).size.height,
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 30),
                        color: ColorRes.black.withOpacity(0.6),
                      ),
                    ),
                    GestureDetector(
                      onTap: controller.onMainTap,
                      // onVerticalDragUpdate: controller.onVerticalDragUpdate,
                      // onVerticalDragEnd: controller.onVerticalDragEnd,
                      child: Container(
                        height: MediaQuery.of(context).size.height,
                        width: MediaQuery.of(context).size.width,
                        color: ColorRes.transparent,
                        margin: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          children: [
                            const Spacer(),
                            VideoTopBar(controller: controller),
                            const Spacer(flex: 2),
                            VideoCenterArea(),
                            const Spacer(flex: 2),
                            VideoBottomArea(controller: controller),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              ],
            );
          },
        ),
      ),
    );
  }
}
