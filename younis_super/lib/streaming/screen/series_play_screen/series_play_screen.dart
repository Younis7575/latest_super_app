import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
 
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_play_screen/widget/movie_play_card.dart';
import 'package:fuodz/streaming/screen/series_play_screen/series_play_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/episode_card.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/name_and_description.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

import '../../../constants/app_text_styles.dart';

class SeriesPlayScreen extends StatelessWidget {
  final Content data;
  final int seasonIndex;
  final int episodeIndex;

  const SeriesPlayScreen(
      {super.key,
      required this.data,
      required this.seasonIndex,
      required this.episodeIndex});

  @override
  Widget build(BuildContext context) {
    final controller = SeriesPlayScreenController(
        movieData: data, seasonIndex: seasonIndex, episodeIndex: episodeIndex);
    controller.init();
    return Scaffold(
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            controller.setPortraitMode();
          }
          if (orientation == Orientation.landscape) {
            controller.setLandscapeMode();
          }
          return SafeArea(
            bottom: false,
            child: GetBuilder<SeriesPlayScreenController>(
              init: controller,
              builder: (c) {
                return Column(
                  children: [
                    MoviePlayCard(
                      playerBaseController: c.playerBaseController,
                      data: data,
                      seasonIndex: seasonIndex,
                      episodeIndex: episodeIndex,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'Episode - ${controller.episodeIndex + 1}',
                                style: const TextStyle(
                                  color: ColorRes.bamboo,
                                  fontFamily: FontRes.medium,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(height: 5),
                            NameAndDescription(
                              title: controller
                                  .movieData
                                  .seasons?[controller.seasonIndex]
                                  .episodes?[controller.episodeIndex]
                                  .title,
                              description: controller
                                  .movieData
                                  .seasons?[controller.seasonIndex]
                                  .episodes?[controller.episodeIndex]
                                  .description,
                            ),
                            const DividerCommon(),
                            ListView.builder(
                              primary: false,
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: (data
                                      .seasons?[seasonIndex].episodes?.length ??
                                  0),
                              itemBuilder: (context, episodeIndex) {
                                Episode? episode = data.seasons?[seasonIndex]
                                    .episodes?[episodeIndex];
                                return InkWell(
                                  onTap: () => controller.onEpisodeChange(
                                      episode: episode, index: episodeIndex),
                                  child: EpisodeCard(
                                    episodes: episode,
                                  ),
                                );
                              },
                            ),
                            Visibility(
                                visible: controller.moreLikeContents.isNotEmpty,
                                child: const DividerCommon(
                                  dividerHeight: 5,
                                )),
                            Visibility(
                              visible: controller.moreLikeContents.isNotEmpty,
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 5),
                                child: Text(
                                  'More like this',
                                  style: AppTextStyle.head5TextStyle(context),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            AspectRatio(
                              aspectRatio: 3.3,
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: ListView.builder(
                                  itemCount: controller.moreLikeContents.length,
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (context, index) {
                                    Content topPickUp =
                                        controller.moreLikeContents[index];
                                    return InkWell(
                                      onTap: () => controller
                                          .onSeriesCardClick(topPickUp),
                                      child: Container(
                                        width: 173,
                                        height: double.infinity,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 5),
                                        child: Stack(
                                          children: [
                                            Image.network(
                                              (topPickUp.poster ?? '').baseUrl,
                                              width: 173,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                return CustomUI.errorBuilder(
                                                    context,
                                                    error,
                                                    stackTrace,
                                                    173,
                                                    double.infinity);
                                              },
                                            ),

                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            SizedBox(
                              height: AppBar().preferredSize.height / 2,
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
