

import 'package:fuodz/spotify/model/episodebycontentmodel.dart' as video;
import 'package:fuodz/spotify/model/episodebycontentmodel.dart' as audio;

import '../../social/helper/imports/common_import.dart';
import '../model/episodebycontentmodel.dart';
import '../model/episodebyseasonmodel.dart';
import '../model/successmodel.dart';
import '../webservice/apiservices.dart';

class EpisodeController extends GetxController {
  var episodeBySeasonModel = EpisodeBySeasonModel().obs;
  var videobycontentmodel = EpisodeByContentModel().obs;
  var audiobycontentmodel = EpisodeByContentModel().obs;
  var addcontenttoplayModel = SuccessModel().obs;

  var videoList = <video.Result>[].obs;
  var audioList = <audio.Result>[].obs;

  var loading = false.obs;
  var videoloading = false.obs;

  var totalRows = 0.obs, totalPage = 0.obs, currentPage = 0.toString();
  var isMorePage = false.obs;
  var audiototalRows = 0.obs, audiototalPage = 0.obs, audiocurrentPage = 0.obs;
  var audioisMorePage = false.obs;
  var doComment = false.obs;
  var loadmore = false.obs;
  
  videosetLoadMore(loadmore) {
    this.loadmore = loadmore;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    clearProvider(); // Clear previous data when the controller is initialized
  }

  void checkIsBuy(bool checkIsBuy) {
    doComment.value = checkIsBuy;
    debugPrint('doComment == $doComment');
  }

  void setLoading(bool isLoading) {
    loading.value = isLoading;
    videoloading.value = isLoading;
  }

  Future<void> getAddContentPlay(
    String contentType,
    String episodeID,
    String audioBookType,
    String contentID,
  ) async {
    setLoading(true);
    addcontenttoplayModel.value = await ApiService().addToPlay(
      contentType,
      episodeID,
      audioBookType,
      contentID,
    );
    debugPrint(
        "addcontenttoplayModel status == ${addcontenttoplayModel.value.status}");
    setLoading(false);
  }

  void clearProvider() {
    debugPrint("<================ clearProvider ================>");
    episodeBySeasonModel.value = EpisodeBySeasonModel();
    videobycontentmodel.value = EpisodeByContentModel();
    audiobycontentmodel.value = EpisodeByContentModel();
    videoList.clear();
    audioList.clear();
    //currentPage.value = 0;
    totalPage.value = 0;
    audiocurrentPage.value = 0;
    audiototalRows.value = 0;
    audiototalPage.value = 0;
  }

  Future<void> getVideoByContent(String contentId, int pageno) async {
    videoloading.value = true;
    videobycontentmodel.value =
        await ApiService().episodeVideoByContent(contentId, pageno);

    if (videobycontentmodel.value.status == 200) {
      setPodcastPaginationData(
          videobycontentmodel.value.totalRows,
          videobycontentmodel.value.totalPage,
          videobycontentmodel.value.currentPage,
          videobycontentmodel.value.morePage);

      if (videobycontentmodel.value.result != null &&
          (videobycontentmodel.value.result?.isNotEmpty ?? false)) {
        videoList.addAll(
            videobycontentmodel.value.result!.map((item) => item).toList());
        final Map<int, video.Result> postMap = {};
        videoList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        videoList.value = postMap.values.toList();

        setLoadMore(false);
      }
    }
    videoloading.value = false;
  }

  void setLoadMore(bool loadmore) {
    this.loadmore.value = loadmore;
  }

  void setPodcastPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
  //  this.currentPage.value = currentPage ?? 0;
    this.totalRows.value = totalRows ?? 0;
    this.totalPage.value = totalPage ?? 0;
    this.isMorePage.value = isMorePage ?? false;

    debugPrint("podcastisMorePage ++ $isMorePage");
    debugPrint("threadTotalRows ++ $totalRows");
    debugPrint("threadtotalPage ++ $totalPage");
    debugPrint("threadcurrentPage ++ $currentPage");
  }

  Future<void> getAudioByContent(String contentId, int pageno) async {
    loading.value = true;
    audiobycontentmodel.value =
        await ApiService().episodeAudioByContent(contentId, pageno);

    setaudioPaginationData(
        audiobycontentmodel.value.totalRows,
        audiobycontentmodel.value.totalPage,
        audiobycontentmodel.value.currentPage,
        audiobycontentmodel.value.morePage);

    if (audiobycontentmodel.value.result != null &&
        (audiobycontentmodel.value.result?.isNotEmpty ?? false)) {
      audioList.addAll(
          audiobycontentmodel.value.result!.map((item) => item).toList());
      final Map<int, audio.Result> postMap = {};
      audioList.forEach((item) {
        postMap[item.id ?? 0] = item;
      });
      audioList.value = postMap.values.toList();

      setLoadMore(false);
    }
    loading.value = false;
  }

  void setaudioPaginationData(int? audiototalRows, int? audiototalPage,
      int? audiocurrentPage, bool? audioisMorePage) {
    this.audiocurrentPage.value = audiocurrentPage ?? 0;
    this.audiototalRows.value = audiototalRows ?? 0;
    this.audiototalPage.value = audiototalPage ?? 0;
    this.audioisMorePage.value = audioisMorePage ?? false;

    debugPrint("Audio  audioisMorePage ++ $audioisMorePage");
    debugPrint("Audio  audiototalRows ++ $audiototalRows");
    debugPrint("Audio  audiototalPage ++ $audiototalPage");
    debugPrint("Audio  audiocurrentPage ++ $audiocurrentPage");
  }

  void openPlayer(int index) {}
}
