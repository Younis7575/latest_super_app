import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
 
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_play_screen/movie_play_screen.dart';
import 'package:fuodz/streaming/screen/series_play_screen/series_play_screen.dart';
import 'package:fuodz/streaming/screen/vlc_screen/vlc_screen.dart';
import 'package:fuodz/streaming/screen/youtube_player_screen/youtube_player_screen.dart';

import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class MovieDetailCard extends StatefulWidget {
  final Content data;

  const MovieDetailCard({super.key, required this.data});

  @override
  State<MovieDetailCard> createState() => _MovieDetailCardState();
}

class _MovieDetailCardState extends State<MovieDetailCard> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<Season> season = [];
    season = widget.data.seasons ?? [];
    List<Episode> episodes = [];
    episodes = season.isNotEmpty ? (season[0].episodes ?? []) : [];
    Episode episode = episodes.isNotEmpty ? episodes[0] : Episode();

    return CutCard(
     painter: RectangleCard(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 220,
          child: Stack(
            children: [
              Image.network((widget.data.poster ?? '').baseUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) {
                return CustomUI.errorBuilder(
                    context, error, stackTrace, double.infinity, 220.0);
              }),
              Container(
                color: ColorRes.black.withOpacity(0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(15),
                          child: InkWell(
                            onTap: () => Get.back(),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: ColorRes.white,
                            ),
                          ),
                        ),
                        const Spacer(),
        
                      ],
                    ),
                    const Spacer(),
                    Visibility(
                      visible: widget.data.contentType == 1
                          ? true
                          : episode.id == null
                              ? false
                              : true,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: InkWell(
                          onTap: _watchNow,
                          child:  Container(
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
                            child: FittedBox(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  width: 120,
                                  height: 25,
                                  color: PaintColor.tranColor,
                                  child: widget.data.contentType == 1
                                      ? Center(
                                        child: Text(
                                            'Watch Now',
                                            style:   TextStyle(
                                              color: AppColor.shimmerBaseColor,
                                              fontFamily: FontRes.medium,
                                              fontSize: 18,
                                            ),
                                          ),
                                      )
                                      : FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Row(
                                          children: [
                                            Text(
                                              'Watch First episode',
                                              
                                              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 10,)
                                            ),
                                            Container(
                                              height: 4,
                                              width: 4,
                                              margin: const EdgeInsets.symmetric(
                                                  horizontal: 3),
                                              decoration: const BoxDecoration(
                                                  // color: ColorRes.whiteSmoke,
                                                  shape: BoxShape.circle),
                                            ),
                                              Text(
                                              seriesStartingNumber,
                                              style: TextStyle(
                                                color: Theme.of(context).textTheme.bodyMedium!.color,
                                                fontFamily: FontRes.medium,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        )),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _watchNow() {
    // if (widget.data.isPremium == 1 && !isSubscribe) {
    //   Get.bottomSheet(const MembershipSheet(), isScrollControlled: true)
    //       .then((value) {
    //     if (Get.isSnackbarOpen) {
    //       Get.back();
    //     }
    //   });
    //   return;
    // }

    // if (interstitialAd != null && !isSubscribe) {
    //   interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
    //       onAdShowedFullScreenContent: (ad) => log('ad showed $ad'),

    //       //when ad went closes
    //       onAdDismissedFullScreenContent: (ad) {
    //         //run something
    //         _checkPremiumOrNot();
    //         ad.dispose();
    //         getInterstitialAdAds();
    //       },
    //       onAdFailedToShowFullScreenContent: (ad, error) {
    //         ad.dispose();
    //         log('failed to show the ad $ad');

    //         getInterstitialAdAds();
    //       });

    //   interstitialAd?.show();
    //   interstitialAd = null;
    // } else {
    _checkPremiumOrNot();
    // }
  }

  void _checkPremiumOrNot() {
    if (widget.data.isPremium == 0) {
      _navigateScreen();
    } else {
      // if (!isSubscribe) {
      //   Get.bottomSheet(const MembershipSheet(), isScrollControlled: true)
      //       .then((value) {
      //     if (Get.isSnackbarOpen) {
      //       Get.back();
      //     }
      //   });
      // } else {
      _navigateScreen();
      // }
    }
  }

  void _navigateScreen() {
    if (widget.data.contentType == 2) {
      if ((widget.data.seasons?.length ?? 0) == 0) {
        return;
      } else if ((widget.data.seasons?.length ?? 0) > 0) {
        if ((widget.data.seasons?[0].episodes?.length ?? 0) == 0) {
          return;
        }
      }
    }

    if (widget.data.sourceType == 1) {
      Get.to(
        () => YoutubePlayerScreen(
          episodeIndex: 0,
          seasonIndex: 0,
          data: widget.data,
        ),
      );
    } else if (widget.data.sourceType == 6 && Platform.isIOS) {
      Get.to(() => VlcScreen(
            data: widget.data,
            seasonIndex: 0,
            episodeIndex: 0,
          ));
    } else {
      if (widget.data.contentType == 1) {
        Get.to(
          () => MoviePlayScreen(
            data: widget.data,
            isMovieScreen: true,
          ),
        )?.then((value) {
          Get.find<PlayerBaseController>().closeController();
        });
      } else {
        List<Season> season = [];
        season = widget.data.seasons ?? [];
        List<Episode> episodes = [];
        episodes = season.isNotEmpty ? (season[0].episodes ?? []) : [];
        Episode episode = episodes.isNotEmpty ? episodes[0] : Episode();
        if (episode.id == null) {
          return;
        }
        if (episode.sourceType == 1) {
          Get.to(
            () => YoutubePlayerScreen(
              data: widget.data,
              seasonIndex: 0,
              episodeIndex: 0,
            ),
          );
        } else if (episode.sourceType == 6 && Platform.isIOS) {
          Get.to(() => VlcScreen(
                data: widget.data,
                seasonIndex: 0,
                episodeIndex: 0,
              ));
        } else {
          Get.to(
            () => SeriesPlayScreen(
              data: widget.data,
              seasonIndex: 0,
              episodeIndex: 0,
            ),
          )?.then((value) {
            Get.find<PlayerBaseController>().closeController();
          });
        }
      }
    }
  }
}
