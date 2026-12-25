import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:get/get.dart';

import 'package:share_plus/share_plus.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/model/content/fetch_saved_content.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_play_screen/series_play_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/screen/vlc_screen/vlc_screen.dart';
import 'package:fuodz/streaming/screen/youtube_player_screen/youtube_player_screen.dart';

import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class SeriesViewScreenController extends BaseController {
  int selectedSeasonIndex = 0;

  Content content;
  List<Episode> episodes = [];
  List<Content> moreLikeContents = [];
  ScrollController scrollController = ScrollController();

  SeriesViewScreenController(this.content);

  @override
  void onReady() {
    fetchMoreLikeContent();

    episodes = content.seasons == null || content.seasons!.isEmpty
        ? []
        : content.seasons?[selectedSeasonIndex].episodes ?? [];
    update();
    super.onReady();
  }

  void onSeasonChange(int index) {
    scrollController.jumpTo(0);
    selectedSeasonIndex = index;
    update();
    episodes = content.seasons?[selectedSeasonIndex].episodes ?? [];
  }

  onSavedBtnClick(int p1) {
    // onBookmarkClick(
    //     id: p1,
    //     onSuccess: (p0) async {
    //       // await prefService.setString(
    //       //   key: pUserData,
    //       //   value: p0,
    //       // );
    //     },
    //     savedUser: savedUser);
  }

  void fetchMoreLikeContent() {
    ApiService().callPost(
      completion: (response) {
        FetchSavedContent result = FetchSavedContent.fromJson(response);
        log('${result.message}');
        if (result.status == true) {
          List<String> list =
              moreLikeContents.map((e) => e.id?.toString() ?? '').toList();
          result.data?.forEach((element) {
            if (!list.contains(element.id?.toString())) {
              moreLikeContents.add(element);
            }
          });
          update();
        }
      },
      param: {
        uContentType: '${content.contentType}',
        uContentId: '${content.id}',
      },
      url: UrlRes.fetchMoreLikeContent,
    );
  }

  void onSeriesCardClick(Content p1) {
    if (p1.contentType == 1) {
      Get.delete<MovieViewScreenController>().then((value) {
        Get.to(() => MovieViewScreen(data: p1), preventDuplicates: false);
      });
    } else {
      Get.delete<SeriesViewScreenController>().then((value) {
        Get.to(() => SeriesViewScreen(data: p1), preventDuplicates: false);
      });
    }
  }

  onShareBtnClick(Content p1) {
    BranchUniversalObject buo = BranchUniversalObject(
        canonicalIdentifier: 'flutter/branch',
        title: p1.title ?? '',
        imageUrl: (p1.poster ?? '').baseUrl,
        contentDescription: p1.description ?? '',
        publiclyIndex: true,
        locallyIndex: true);
    BranchLinkProperties lp = BranchLinkProperties();
    String dataResponse = jsonEncode(p1.toJson());
    lp.addControlParam(uContentId, dataResponse);
    if (GetPlatform.isIOS) {
      if (buo.imageUrl != '') {
        FlutterBranchSdk.showShareSheet(
            buo: buo, linkProperties: lp, messageText: cCheckOut);
      } else {
        rootBundle.load(AssetRes.iosAppIcon).then((data) {
          FlutterBranchSdk.shareWithLPLinkMetadata(
              buo: buo,
              linkProperties: lp,
              icon: data.buffer.asUint8List(),
              title: p1.description ?? '');
        });
      }
    } else {
      FlutterBranchSdk.getShortUrl(buo: buo, linkProperties: lp).then((value) {
        Share.share("$cCheckOut ${value.result}", subject: p1.title ?? '');
      });
    }
  }

  void onEpisodeClick(int episodeIndex, Episode episode, Content data) {
    // if (data.isPremium == 1 && !isSubscribe) {
    //   Get.bottomSheet(const MembershipSheet(), isScrollControlled: true)
    //       .then((value) {
    //     if (Get.isSnackbarOpen) {
    //       Get.back();
    //     }
    //   });
    //   return;
    // } else {
    //   interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
    //       onAdShowedFullScreenContent: (ad) => log('ad showed $ad'),
    //       onAdDismissedFullScreenContent: (ad) {
    //         navigateScreen(episodeIndex, episode);
    //         ad.dispose();
    //         getInterstitialAds();
    //       },
    //       onAdFailedToShowFullScreenContent: (ad, error) {
    //         ad.dispose();
    //         getInterstitialAds();
    //       });

    //   interstitialAd?.show();
    //   interstitialAd = null;
    // }
    navigateScreen(episodeIndex, episode);
  }

  void navigateScreen(int episodeIndex, Episode episode) {
    if (episode.sourceType == 1) {
      Get.to(
        () => YoutubePlayerScreen(
          data: content,
          seasonIndex: selectedSeasonIndex,
          episodeIndex: episodeIndex,
        ),
      );
    } else if (episode.sourceType == 6 && Platform.isIOS) {
      Get.to(() => VlcScreen(
            data: content,
            seasonIndex: selectedSeasonIndex,
            episodeIndex: episodeIndex,
          ));
    } else {
      Get.to(
        () => SeriesPlayScreen(
          data: content,
          seasonIndex: selectedSeasonIndex,
          episodeIndex: episodeIndex,
        ),
      )?.then((value) {
        Get.find<PlayerBaseController>().closeController();
      });
    }
  }
}
