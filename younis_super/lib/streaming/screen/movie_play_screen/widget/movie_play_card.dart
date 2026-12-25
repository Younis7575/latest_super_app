import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_play_screen/widget/video_player_card.dart';

class MoviePlayCard extends StatelessWidget {
  final Content data;
  final int seasonIndex;
  final int episodeIndex;
  final PlayerBaseController playerBaseController;

  const MoviePlayCard(
      {super.key,
      required this.data,
      required this.seasonIndex,
      required this.episodeIndex,
      required this.playerBaseController});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlayerBaseController>(
      init: playerBaseController,
      builder: (controller) {
        return InkWell(
          onTap: controller.onMainTap,
          child: SizedBox(
            height: 230,
            width: MediaQuery.of(context).size.width,
            child: VideoPlayerCard(controller: controller),
          ),
        );
      },
    );
  }
}
