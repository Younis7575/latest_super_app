import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';
import 'package:video_player/video_player.dart';
import 'package:volume_controller/volume_controller.dart';

enum PlayerLog { playing, loading, error }

class PlayerBaseController extends BaseController {
  late VideoPlayerController videoPlayerController;

  PlayerLog playerLog = PlayerLog.loading;

  final VolumeController _volumeController = VolumeController();

  bool isAudioPlay = true;
  bool isMainTap = true;
  bool isPlay = true;
  bool isBrightnessVisible = false;
  bool isVolumeVisible = false;
  double currentVol = 0;

  double _dragValue = 0;

  String _title = '';

  String get title => _title;

  void initializePlayer(
      {required Content data,
      required int seasonIndex,
      required int episodeIndex}) async {
    _title = data.title ?? '';
    update();
    playerLog = PlayerLog.loading;
    _initVideoPlayer(
      data: data,
      seasonIndex: seasonIndex,
      episodeIndex: episodeIndex,
    );
  }

  void _initVideoPlayer(
      {required Content data,
      required int seasonIndex,
      required int episodeIndex}) {
    videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(CommonFun.getVideoUrl(data, seasonIndex, episodeIndex)),
    )..initialize().then((_) {
        ApiService().callPost(
            completion: (response) {},
            url: UrlRes.viewContent,
            param: {
              uContentType: '${data.contentType}',
              uContentId:
                  CommonFun.getContentId(data, seasonIndex, episodeIndex)
                      .toString()
            });
      });
    videoPlayerController.play();
    if (!isAudioPlay) {
      videoPlayerController.setVolume(0);
    }
    update();
    videoPlayerController.addListener(() async {
      if (videoPlayerController.value.hasError) {
        playerLog = PlayerLog.error;
        isMainTap = false;
        update();
      }
      if (videoPlayerController.value.isInitialized) {
        playerLog = PlayerLog.playing;
        update();
      }
    });
  }

  void onMainTap() {
    if (isMainTap) {
      isMainTap = false;
    } else {
      isMainTap = true;
    }
    update();
  }

  // Player play pause
  void onPlayPause() {
    HapticFeedback.mediumImpact();
    isMainTap = true;
    if (isPlay) {
      isPlay = false;
    } else {
      isPlay = true;
    }

    if (videoPlayerController.value.isPlaying) {
      videoPlayerController.pause();
    } else {
      videoPlayerController.play();
    }

    update();
  }

  void onForwardClick() {
    videoPlayerController.seekTo(
      Duration(
        seconds:
            (videoPlayerController.value.position.inSeconds) + skipVideoCount,
      ),
    );
  }

  void onBackwardClick() {
    videoPlayerController.seekTo(
      Duration(
        seconds:
            (videoPlayerController.value.position.inSeconds) - skipVideoCount,
      ),
    );
  }

  void onAudioBtnClick() async {
    if (isAudioPlay) {
      await videoPlayerController.setVolume(0);

      isAudioPlay = false;
    } else {
      await videoPlayerController.setVolume(1);

      isAudioPlay = true;
    }
    update();
  }

  void onVerticalDragEnd(DragEndDetails details) {
    isBrightnessVisible = false;
    isVolumeVisible = false;
    update();
  }

  void onVerticalDragUpdate(DragUpdateDetails details) {
    if (isMainTap) return;
    if (details.localPosition.dx >
        (MediaQuery.of(Get.context!).size.width / 2)) {
      isVolumeVisible = true;
      isBrightnessVisible = false;
      if (!isBrightnessVisible) {
        if (details.delta.direction > 0) {
          if (currentVol != 0) {
            _dragValue--;
          }
        } else {
          if (currentVol != 1) {
            _dragValue++;
          }
        }
        currentVol = max(0, min(_dragValue / 100, 1));
        _volumeController.setVolume(currentVol, showSystemUI: false);
      }
    } else {
      isBrightnessVisible = true;
      isVolumeVisible = false;
    }
    update();
  }

  Future<void> closeController() async {
    await videoPlayerController.dispose();
  }

  Future<void> pauseController() async {
    await videoPlayerController.pause();
  }

  @override
  void onClose() {
    closeController();
    super.onClose();
  }
}
