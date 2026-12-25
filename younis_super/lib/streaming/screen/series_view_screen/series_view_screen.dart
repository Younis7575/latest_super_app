import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:sticky_headers/sticky_headers/widget.dart';
 
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/widget/movie_detail_card.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/widget/movie_detail_view.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/episode_card.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/sticky_header_episode_tab.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import '../../../constants/app_text_styles.dart';

class SeriesViewScreen extends StatelessWidget {
  final Content data;

  const SeriesViewScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final controller = SeriesViewScreenController(data);
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MovieDetailCard(data: data),
            GetBuilder<SeriesViewScreenController>(
              init: controller,
              builder: (controller) {
                List<Season> season = [];
                season = data.seasons ?? [];
                List<Episode> episodes = [];
                episodes = season.isNotEmpty ? (season[0].episodes ?? []) : [];
                Episode episode = episodes.isNotEmpty ? episodes[0] : Episode();
                return Expanded(
                  child: SingleChildScrollView(
                    controller: controller.scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          height: 10,
                        ),
                        MovieDetailView(
                          data: data,
                          onBookmarkClick: controller.onSavedBtnClick,
                          onShareBtnClick: controller.onShareBtnClick,
                        ),
                        Visibility(
                          visible: episode.id == null,
                          child: StickyHeader(
                            header: StickyHeaderEpisodeTab(
                                onSeasonChange: controller.onSeasonChange,
                                data: data,
                                selectedIndex: controller.selectedSeasonIndex),
                            content: ListView.builder(
                              primary: false,
                              shrinkWrap: true,
                              padding: EdgeInsets.only(
                                  bottom: AppBar().preferredSize.height / 2),
                              itemCount: controller.episodes.length,
                              itemBuilder: (context, episodeIndex) {
                                Episode? episode =
                                    controller.episodes[episodeIndex];
                                return InkWell(
                                  onTap: () => controller.onEpisodeClick(
                                      episodeIndex, episode, data),
                                  child: EpisodeCard(episodes: episode),
                                );
                              },
                            ),
                          ),
                        ),
                        Visibility(
                          visible: episode.id == null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                              const SizedBox(height: 10),
                              AspectRatio(
                                aspectRatio: 3.3,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: ListView.builder(
                                    itemCount:
                                        controller.moreLikeContents.length,
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      Content topPickUp =
                                          controller.moreLikeContents[index];
                                      return InkWell(
                                        onTap: () {
                                          controller
                                              .onSeriesCardClick(topPickUp);
                                        },
                                        child: Container(
                                          width: 173,
                                          height: double.infinity,
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 5),
                                          child: Stack(
                                            children: [
                                              Image.network(
                                                (topPickUp.poster ?? '')
                                                    .baseUrl,
                                                width: 173,
                                                height: double.infinity,
                                                fit: BoxFit.cover,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
