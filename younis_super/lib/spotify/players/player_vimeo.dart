import 'package:fuodz/spotify/spotify_controller/player_controler.dart';
import 'package:fuodz/spotify/utils/color.dart';
import 'package:fuodz/spotify/utils/constant.dart';
import 'package:fuodz/spotify/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:flutter/services.dart';

class PlayerVimeo extends StatefulWidget {
  final int? videoId, videoType, typeId, stopTime, contentID;
  final String? playType, videoUrl, vUploadType, videoThumb;
  const PlayerVimeo(
      this.contentID,
      this.playType,
      this.videoId,
      this.videoType,
      this.typeId,
      // this.otherId,
      this.videoUrl,
      this.stopTime,
      this.vUploadType,
      this.videoThumb,
      {super.key});

  @override
  State<PlayerVimeo> createState() => PlayerVimeoState();
}

class PlayerVimeoState extends State<PlayerVimeo> {
  String? vUrl;
  late PlayerController playerProvider;
  int? playerCPosition, videoDuration;

  @override
  void initState() {
    playerProvider = Get.find()<PlayerController>(context, listen: false);
    super.initState();
    vUrl = widget.videoUrl;
    if (!(vUrl ?? "").contains("https://vimeo.com/")) {
      vUrl = "https://vimeo.com/$vUrl";
    }
    debugPrint("vUrl===> $vUrl");

    _addVideoView();
  }

  _addVideoView() async {
    // if (widget.playType == "Video" || widget.playType != "Show") {
    //   /* Add Video view */
    playerProvider.getAddContentPlay(
        1 as String, widget.videoId.toString(), 2 as String, widget.contentID.toString());
    // }
  }

  @override
  void dispose() {
    if (!(kIsWeb) || !(Constant.isTV)) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (didPop) {
        onBackPressed();
      },
      child: Scaffold(
        backgroundColor: black,
        body: SafeArea(
          child: Stack(
            children: [
              // VimeoVideoPlayer(
              //   url: vUrl ?? "",
              //   autoPlay: true,
              //   systemUiOverlay: const [],
              //   deviceOrientation: const [
              //     DeviceOrientation.landscapeLeft,
              //     DeviceOrientation.landscapeRight,
              //   ],
              //   startAt: Duration(milliseconds: widget.stopTime ?? 0),
              //   onProgress: (timePoint) {
              //     playerCPosition = timePoint.inMilliseconds;
              //     debugPrint("playerCPosition :===> $playerCPosition");
              //   },
              //   onFinished: () async {
              //     /* Remove From Continue */
              //     await playerProvider.removeFromContinue(
              //         widget.contentID as String, 1 as String, "${widget.videoId}", 2 as String);
              //   },
              // ),
              if (!kIsWeb)
                Positioned(
                  top: 15,
                  left: 15,
                  child: SafeArea(
                    child: InkWell(
                      onTap: onBackPressed,
                      focusColor: gray.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      child: Utils.buildBackBtnDesign(context),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> onBackPressed() async {
    if (!(kIsWeb) || !(Constant.isTV)) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    debugPrint("onBackPressed playerCPosition :===> $playerCPosition");
    debugPrint("onBackPressed videoDuration :===> $videoDuration");
    debugPrint("onBackPressed playType :===> ${widget.playType}");
    // if (widget.playType == "Video" || widget.playType == "Show") {
    if ((playerCPosition ?? 0) > 0) {
      /* Add to Continue */
      await playerProvider.addToContinue(
          widget.contentID as String, 1 as String, "$playerCPosition", "${widget.videoId}", 2 as String);
      if (!mounted) return Future.value(false);
      Navigator.pop(context, true);
      return Future.value(true);
    } else {
      if (!mounted) return Future.value(false);
      Navigator.pop(context, false);
      return Future.value(true);
    }
    // } else {
    //   if (!mounted) return Future.value(false);
    //   Navigator.pop(context, false);
    //   return Future.value(true);
    // }
  }
}
