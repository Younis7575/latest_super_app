import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/vlc_screen/widget/vlc_action_button.dart';
import 'package:fuodz/streaming/screen/vlc_screen/widget/vlc_error.dart';
import 'package:fuodz/streaming/screen/vlc_screen/widget/vlc_loader.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

enum VlcState { playing, loading, error }

class VlcScreen extends StatefulWidget {
  final Content data;
  final int seasonIndex;
  final int episodeIndex;

  const VlcScreen(
      {Key? key,
      required this.data,
      required this.seasonIndex,
      required this.episodeIndex})
      : super(key: key);

  @override
  State<VlcScreen> createState() => _VlcScreenState();
}

class _VlcScreenState extends State<VlcScreen> with TickerProviderStateMixin {
  late VlcPlayerController _vlcController;
  bool _isAudioPlay = true;
  bool _isFullScreen = false;
  bool _isActionButtonVisible = false;
  String _sourceUrl = '';
  bool _isSourceUrlValid = false;
  VlcState vlcState = VlcState.loading;
  bool _isFirstTime = true;

  @override
  void initState() {
    _initVlcPlayer(
        data: widget.data,
        episodeIndex: widget.episodeIndex,
        seasonIndex: widget.seasonIndex);

    super.initState();
  }

  Future<void> _audioPlaying() async {
    if (_isAudioPlay) {
      _isAudioPlay = false;
      await _vlcController.setVolume(0);
      setState(() {});
    } else {
      _isAudioPlay = true;
      await _vlcController.setVolume(100);
      setState(() {});
    }
  }

  Future<void> _forceLandscape() async {
    setState(() {
      _isFullScreen = true;
    });
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _forcePortrait(bool isBack) async {
    setState(() {
      _isFullScreen = false;
    });
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values); // to re-show bars
    if (isBack) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    VlcPlayer? vlcPlayer;
    if (_isSourceUrlValid) {
      vlcPlayer = VlcPlayer(
        controller: _vlcController,
        aspectRatio: _vlcController.value.aspectRatio,
      );
    }
    return Scaffold(
      backgroundColor: ColorRes.black,
      body: SafeArea(
          child: Stack(
        children: [
          _isSourceUrlValid
              ? Center(
                  child: vlcPlayer,
                )
              : const SizedBox(),
          vlcState == VlcState.loading
              ? const VlcLoader()
              : vlcState == VlcState.error
                  ? const VlcError()
                  : vlcState == VlcState.playing
                      ? VlcActionButton(
                          onActionButtonCallBack: (p0) {
                            _isActionButtonVisible = p0;
                            setState(() {});
                          },
                          isActionButtonVisible: _isActionButtonVisible,
                          controller: _vlcController,
                          isAudioPlay: _isAudioPlay,
                          isFullScreen: _isFullScreen,
                          onAudioPlaying: _audioPlaying,
                          onLandScape: _forceLandscape,
                          onPortrait: _forcePortrait,
                        )
                      : const SizedBox()
        ],
      )),
    );
  }

  _initVlcPlayer(
      {required Content data,
      required int seasonIndex,
      required int episodeIndex}) {
    _sourceUrl = CommonFun.getVideoUrl(data, seasonIndex, episodeIndex);
    log('URL : ${CommonFun.getVideoUrl(data, seasonIndex, episodeIndex)}');
    _isSourceUrlValid = Uri.parse(_sourceUrl).isAbsolute;
    if (_isSourceUrlValid) {
      _vlcController = VlcPlayerController.network(
        _sourceUrl,
        hwAcc: HwAcc.full,
      );

      _vlcController.addOnInitListener(() async {
        await _vlcController.startRendererScanning();
      });
      _vlcController.addOnRendererEventListener((type, id, name) {
        debugPrint('OnRendererEventListener $type $id $name');
      });

      _vlcController.addListener(getPlayingState);
    } else {
      vlcState = VlcState.error;
      setState(() {});
    }
  }

  void getPlayingState() {
    switch (_vlcController.value.playingState) {
      case PlayingState.initializing:
        break;
      case PlayingState.initialized:
        vlcState = VlcState.loading;
        setState(() {});
        break;
      case PlayingState.stopped:
        break;
      case PlayingState.paused:
        break;
      case PlayingState.ended:
        break;
      case PlayingState.buffering:
        vlcState = VlcState.loading;
        setState(() {});
        break;
      case PlayingState.playing:
        vlcState = VlcState.playing;
        if (_isFirstTime) {
          ApiService().callPost(
              completion: (response) {},
              url: UrlRes.viewContent,
              param: {
                uContentType: '${widget.data.contentType}',
                uContentId: CommonFun.getContentId(
                  widget.data,
                  widget.seasonIndex,
                  widget.episodeIndex,
                ).toString()
              });
        }
        _isFirstTime = false;
        setState(() {});
        break;
      case PlayingState.recording:
        break;
      case PlayingState.error:
        vlcState = VlcState.error;
        setState(() {});
        break;
    }
  }

  @override
  Future<void> dispose() async {
    super.dispose();
    await _vlcController.stopRecording();
    await _vlcController.stopRendererScanning();
    await _vlcController.dispose();
  }
}
