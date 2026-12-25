// ignore_for_file: unused_field
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:simple_pip_mode/simple_pip.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/utils/app_common.dart';

import 'package:get/get.dart';




class YoutubePlayerScreen extends StatefulWidget {
  final String? url;
  final String? img;

  YoutubePlayerScreen({this.url, this.img});

  @override
  _YoutubePlayerScreenState createState() => _YoutubePlayerScreenState();
}

class _YoutubePlayerScreenState extends State<YoutubePlayerScreen> {
  late YoutubePlayerController youtubePlayerController;
  late String videoId;

  // Reactive variables
  bool isPlayerReady = false;
  bool visibleOption = true;

  @override
  void initState() {
    super.initState();
    initPlayer();
  }

  void initPlayer() {
    videoId = YoutubePlayer.convertUrlToId(widget.url!)!;
    youtubePlayerController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        mute: false,
        autoPlay: true,
        disableDragSeek: false,
        loop: false,
        isLive: false,
        forceHD: false,
        enableCaption: true,
        showLiveFullscreenButton: false,
      ),
    )..addListener(listener);
  }

  void listener() {
    if (isPlayerReady && mounted && !youtubePlayerController.value.isFullScreen) {
      setState(() {});
    }
  }

  void exitScreen() {
    if (youtubePlayerController.value.isFullScreen) {
      youtubePlayerController.toggleFullScreenMode();
    }
    Get.back();
  }

  @override
  void dispose() {
    youtubePlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        exitScreen();
        return true;
      },
      child: Scaffold(
        body: YoutubePlayerBuilder(
          onExitFullScreen: () {
            SystemChrome.setPreferredOrientations(DeviceOrientation.values);
          },
          onEnterFullScreen: () {
            youtubePlayerController.toggleFullScreenMode();
          },
          player: YoutubePlayer(
            controller: youtubePlayerController,
            showVideoProgressIndicator: true,
            progressIndicatorColor: Colors.white,
            thumbnail: Image.network(widget.img!, fit: BoxFit.fill).cornerRadiusWithClipRRect(0),
            progressColors: ProgressBarColors(
              playedColor: Colors.white,
              bufferedColor: Colors.grey.shade200,
              handleColor: Colors.white,
              backgroundColor: Colors.grey,
            ),
            onReady: () {
              isPlayerReady = true;
            },
            onEnded: (data) {
              // Handle video end if needed
            },
          ),
          builder: (context, player) {
            return Stack(
              alignment: Alignment.topLeft,
              children: [
                player,
                if (visibleOption)
                  Positioned(
                    top: 30,
                    left: 8,
                    right: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white, size: 25.0),
                          onPressed: exitScreen,
                        ),
                        if (Platform.isAndroid)
                          IconButton(
                            icon: const Icon(Icons.picture_in_picture_alt_outlined, color: Colors.white, size: 25.0),
                            onPressed: () {
                              SimplePip(onPipEntered: () {
                                setState(() {
                                  visibleOption = false;
                                });
                              }, onPipExited: () {
                                setState(() {
                                  visibleOption = true;
                                });
                              }).enterPipMode();
                            },
                          ),
                      ],
                    ),
                  ),
                Positioned(
                  bottom: 100,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(CupertinoIcons.gobackward_10, color: Colors.white, size: 30),
                        onPressed: () {
                          Duration currentPosition = youtubePlayerController.value.position;
                          Duration targetPosition = currentPosition - const Duration(seconds: 10);
                          youtubePlayerController.seekTo(targetPosition);
                        },
                      ),
                      GestureDetector(
                        onTap: () {
                          if (isPlayerReady) {
                            youtubePlayerController.value.isPlaying
                                ? youtubePlayerController.pause()
                                : youtubePlayerController.play();
                            setState(() {});
                          }
                        },
                        child: SizedBox(height: 50, width: 50),
                      ),
                      IconButton(
                        icon: Icon(CupertinoIcons.goforward_10, color: Colors.white, size: 30),
                        onPressed: () {
                          Duration currentPosition = youtubePlayerController.value.position;
                          Duration targetPosition = currentPosition + const Duration(seconds: 10);
                          youtubePlayerController.seekTo(targetPosition);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


