import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YoutubePlayerScreen extends StatefulWidget {
  final Content data;
  final int seasonIndex;
  final int episodeIndex;

  const YoutubePlayerScreen(
      {super.key,
      required this.data,
      required this.seasonIndex,
      required this.episodeIndex});

  @override
  State<YoutubePlayerScreen> createState() => _YoutubePlayerScreenState();
}

class _YoutubePlayerScreenState extends State<YoutubePlayerScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    String url = YoutubePlayer.convertUrlToId(CommonFun.getVideoUrl(
            widget.data, widget.seasonIndex, widget.episodeIndex)) ??
        '';
    _controller = YoutubePlayerController(
      initialVideoId: url,
      flags: const YoutubePlayerFlags(
        mute: false,
        autoPlay: true,
        disableDragSeek: false,
        loop: false,
        isLive: false,
        forceHD: false,
        enableCaption: true,
      ),
    )..addListener(() {});
  }

  @override
  void deactivate() {
    _controller.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        onEnded: (metaData) {},
        onReady: () {
          if (YoutubePlayer.convertUrlToId(CommonFun.getVideoUrl(
                  widget.data, widget.seasonIndex, widget.episodeIndex)) !=
              null) {
            ApiService().callPost(
              completion: (response) {},
              url: UrlRes.viewContent,
              param: {
                uContentType: '${widget.data.contentType}',
                uContentId: CommonFun.getContentId(
                        widget.data, widget.seasonIndex, widget.episodeIndex)
                    .toString()
              },
            );
          }
        },
        topActions: [
          SafeArea(
            bottom: false,
            child: InkWell(
              onTap: () {
                // SystemChrome.setPreferredOrientations([
                //   DeviceOrientation.portraitUp,
                //   DeviceOrientation.portraitDown,
                // ]).then((value) {
                Get.back();
                // });
              },
              child: Container(
                margin: const EdgeInsets.all(15),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: ColorRes.white,
                ),
              ),
            ),
          ),
        ],
        showVideoProgressIndicator: true,
        thumbnail: Container(),
        progressIndicatorColor: PaintColor.PaintNeon,
        progressColors: ProgressBarColors(
            bufferedColor: PaintColor.PaintNeon.withOpacity(0.5),
            playedColor: PaintColor.PaintNeon,
            backgroundColor: ColorRes.nobel,
            handleColor: PaintColor.PaintNeon),
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: player),
        );
      },
    );
  }
}
