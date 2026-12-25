import 'package:flutter/services.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';


import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class ChewieVideoController extends GetxController {
  late VideoPlayerController videoPlayerController;
  ChewieController? chewieController;
  RxBool isInitialized = false.obs;
  final String url;

  ChewieVideoController(this.url);

  // Initialize the video player and ChewieController
  Future<void> initializePlayer() async {
    videoPlayerController = VideoPlayerController.network(url);
    await videoPlayerController.initialize();
    _createChewieController();
    isInitialized.value = true;
  }

  void _createChewieController() {
    chewieController = ChewieController(
      videoPlayerController: videoPlayerController,
      autoPlay: true,
      looping: true,
      deviceOrientationsAfterFullScreen: [
        DeviceOrientation.portraitDown,
        DeviceOrientation.portraitUp,
      ],
      hideControlsTimer: const Duration(seconds: 1),
      materialProgressColors: ChewieProgressColors(
        playedColor: const Color(0xFF00A3FF),
        handleColor: const Color(0xFF00A3FF),
        backgroundColor: const Color(0xFF777777),
        bufferedColor: const Color(0xFFBBBBBB),
      ),
    );
  }

  @override
  void onClose() {
    videoPlayerController.dispose();
    chewieController?.dispose();
    super.onClose();
  }
}
