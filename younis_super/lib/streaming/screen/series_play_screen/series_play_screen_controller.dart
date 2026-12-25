import 'dart:io';

import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/model/content/fetch_saved_content.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/vlc_screen/vlc_screen.dart';
import 'package:fuodz/streaming/screen/youtube_player_screen/youtube_player_screen.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class SeriesPlayScreenController extends BaseController {
  List<Content> moreLikeContents = [];
  Content movieData;
  int seasonIndex;
  int episodeIndex;

  final playerBaseController = Get.find<PlayerBaseController>();

  SeriesPlayScreenController(
      {required this.movieData,
      required this.seasonIndex,
      required this.episodeIndex});

  void init() {
    playerBaseController.initializePlayer(
        data: movieData, seasonIndex: seasonIndex, episodeIndex: episodeIndex);
    fetchMoreLikeContent();
  }

  void fetchMoreLikeContent() {
    ApiService().callPost(
      completion: (response) {
        FetchSavedContent result = FetchSavedContent.fromJson(response);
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
        uContentType: '${movieData.contentType}',
        uContentId: '${movieData.id}',
        uStart: moreLikeContents.length,
        uLimit: '$cLimit'
      },
      url: UrlRes.fetchMoreLikeContent,
    );
  }

  void onEpisodeChange({Episode? episode, required int index}) async {
    if (episode?.id ==
        movieData.seasons?[seasonIndex].episodes?[episodeIndex].id) return;
    await playerBaseController.pauseController();
    if (episode?.sourceType == 1) {
      Get.to(() => YoutubePlayerScreen(
          data: movieData, seasonIndex: seasonIndex, episodeIndex: index));
    } else if (episode?.sourceType == 6 && Platform.isIOS) {
      Get.to(() => VlcScreen(
          data: movieData, seasonIndex: seasonIndex, episodeIndex: index));
    } else {
      playerBaseController.initializePlayer(
          data: movieData, seasonIndex: seasonIndex, episodeIndex: index);
    }
    episodeIndex = index;
    update();
  }

  void onSeriesCardClick(Content p1) {
    if (p1.isPremium == 0) {
      _navigateScreen(p1);
    } else {
      // if (!isSubscribe) {
      //   Get.bottomSheet(const MembershipSheet(), isScrollControlled: true)
      //       .then((value) {
      //     if (Get.isSnackbarOpen) {
      //       Get.back();
      //     }
      //   });
      // } else {
      _navigateScreen(p1);
      // }
    }
  }

  void _navigateScreen(Content p1) {
    if (p1.contentType == 1) {
      playerBaseController.closeController().then((value) {
        Get.delete<MovieViewScreenController>().then((value) {
          Get.off(() => MovieViewScreen(data: p1), preventDuplicates: false);
        });
      });
    } else {
      playerBaseController.closeController().then((value) {
        Get.delete<SeriesViewScreenController>().then((value) {
          Get.off(() => SeriesViewScreen(data: p1), preventDuplicates: false);
        });
      });
    }
  }
}
