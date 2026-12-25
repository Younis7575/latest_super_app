import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/model/content/fetch_saved_content.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen_controller.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class MoviePlayScreenController extends BaseController {
  Content movieData;

  MoviePlayScreenController(this.movieData);

  final playerBaseController = Get.find<PlayerBaseController>();

  List<Content> moreLikeContents = [];

  void init() {
    playerBaseController.initializePlayer(
        data: movieData, seasonIndex: 0, episodeIndex: 0);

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

  void onMovieCardClick(Content p1) {
    _navigateScreen(p1);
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
          Get.to(() => SeriesViewScreen(data: p1), preventDuplicates: false);
        });
      });
    }
  }
}
