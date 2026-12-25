import 'package:flutter/material.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class StickyHeaderEpisodeTab extends StatelessWidget {
  final Content data;
  final int selectedIndex;
  final Function(int) onSeasonChange;

  const StickyHeaderEpisodeTab(
      {super.key,
      required this.data,
      required this.selectedIndex,
      required this.onSeasonChange});

  @override
  Widget build(BuildContext context) {
    List<Season> season = [];
    season = data.seasons ?? [];
    List<Episode> episodes = [];
    episodes = season.isNotEmpty ? (season[0].episodes ?? []) : [];
    Episode episode = episodes.isNotEmpty ? episodes[0] : Episode();
    return episode.id == null
        ? const SizedBox()
        : Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: double.infinity,
                  height: (35 + 2 + 20 + 2),
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
              Visibility(
                visible: (data.seasons ?? []).isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DividerCommon(dividerHeight: 2),
                    Container(
                      height: 35,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      child: ListView.builder(
                        itemCount: (data.seasons?.length ?? 0),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          Season? seasonData = data.seasons?[index];
                          bool isSelected = selectedIndex == index;
                          return InkWell(
                            onTap: () => onSeasonChange(index),
                            child: Container(
                              height: 35,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? ColorRes.bamboo:ColorRes.red,
                              ),
                              padding: const EdgeInsets.all(1),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? ColorRes.bamboo:ColorRes.red,
                                ),
                                alignment: Alignment.center,
                                child: Text(seasonData?.title ?? '',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            color: isSelected
                                                ? ColorRes.white
                                                : null,
                                            fontFamily: FontRes.medium)),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const DividerCommon(dividerHeight: 2),
                  ],
                ),
              ),
            ],
          );
  }
}
