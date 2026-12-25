

import 'package:fuodz/spotify/model/getcontentbyartistmodel.dart';
import 'package:fuodz/spotify/model/getcontentbyartistmodel.dart' as content;
import 'package:fuodz/spotify/model/getcontentbyartistmodel.dart' as novel;
import 'package:fuodz/spotify/model/getcontentbyartistmodel.dart' as music;

import 'package:fuodz/spotify/model/threadslistmodel.dart' as thread;

import 'package:fuodz/spotify/model/threadslistmodel.dart';
import 'package:get/get.dart';

import '../model/artistprofilemodel.dart';
import '../model/avatarmodel.dart';
import '../model/getcontentbyartistmodel.dart';
import '../model/successmodel.dart';
import '../webservice/apiservices.dart';

class AvatarController extends GetxController {
  Rx<AvatarModel> avatarModel = AvatarModel().obs;
  Rx<ArtistProfileModel> artistProfileModel = ArtistProfileModel().obs;

  Rx<SuccessModel> addRemoveFollowModel = SuccessModel().obs;
  Rx<GetContentByArtistMdel> getContentByArtistModel =
      GetContentByArtistMdel().obs;
  Rx<GetContentByArtistMdel> getNovelByArtistModel =
      GetContentByArtistMdel().obs;
  Rx<GetContentByArtistMdel> getMusicByArtistModel =
      GetContentByArtistMdel().obs;
  Rx<ThreadsListModel> threadsByArtistModel = ThreadsListModel().obs;

  RxBool loading = false.obs;
  RxBool threadLoading = false.obs;
  RxBool musicLoading = false.obs;
  RxBool novelLoading = false.obs;

  RxBool isLoading = false.obs, loadMore = false.obs;
  RxInt? totalRows, totalPage, currentPage;
  RxBool? isMorePage = false.obs;
  RxList<content.Result> contentDataList = <content.Result>[].obs;

  // Music
  RxInt? musictotalRows, musictotalPage, musiccurrentPage;
  RxBool? musicIsMorePage = false.obs;
  RxList<music.Result> musicDataList = <music.Result>[].obs;

  // Novel
  RxInt? noveltotalRows, noveltotalPage, novelcurrentPage;
  RxBool? novelIsMorePage = false.obs;
  RxList<novel.Result> novelDataList = <novel.Result>[].obs;

  // Threads
  RxInt? threadstotalRows, threadstotalPage, threadscurrentPage;
  RxBool? threadsIsMorePage = false.obs;
  RxList<thread.Result> threadDataList = <thread.Result>[].obs;

  RxInt selectedTab = 0.obs;

  void setContentDataPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage = currentPage.obs as RxInt?;
    this.totalRows = totalRows.obs as RxInt?;
    this.totalPage = totalPage.obs as RxInt?;
    this.isMorePage = isMorePage.obs as RxBool?;
  }

  void setMusicDataPaginationData(int? musictotalRows, int? musictotalPage,
      int? musiccurrentPage, bool? musicIsMorePage) {
    this.musiccurrentPage = musiccurrentPage.obs as RxInt?;
    this.musictotalRows = musictotalRows.obs as RxInt?;
    this.musictotalPage = musictotalPage.obs as RxInt?;
    this.musicIsMorePage = musicIsMorePage.obs as RxBool?;
  }

  void setNovelDataPaginationData(int? noveltotalRows, int? noveltotalPage,
      int? novelcurrentPage, bool? novelIsMorePage) {
    this.novelcurrentPage = novelcurrentPage.obs as RxInt?;
    this.noveltotalRows = noveltotalRows.obs as RxInt?;
    this.noveltotalPage = noveltotalPage.obs as RxInt?;
    this.novelIsMorePage = novelIsMorePage.obs as RxBool?;
  }

  void setThreadsDataPaginationData(int? threadstotalRows,
      int? threadstotalPage, int? threadscurrentPage, bool? threadsIsMorePage) {
    this.threadscurrentPage = threadscurrentPage.obs as RxInt?;
    this.threadstotalRows = threadstotalRows.obs as RxInt?;
    this.threadstotalPage = threadstotalPage.obs as RxInt?;
    this.threadsIsMorePage = threadsIsMorePage.obs as RxBool?;
  }

  void setLoading(bool isLoading) {
    loading.value = isLoading;
    threadLoading.value = isLoading;
    musicLoading.value = isLoading;
    novelLoading.value = isLoading;
  }

  Future<void> getAvatar() async {
    setLoading(true);
    avatarModel.value = await ApiService().getAvatar();
    setLoading(false);
  }

  Future<void> getArtistProfile(String artistID) async {
    setLoading(true);
    artistProfileModel.value = await ApiService().getArtist(artistID);
    setLoading(false);
  }

  Future<void> getContentByArtistID(
      String type, String artistID, int pageNo) async {
    isLoading.value = true;
    getContentByArtistModel.value =
        await ApiService().getContentByArtist(type, artistID, pageNo);

    if (getContentByArtistModel.value.status == 200) {
      setContentDataPaginationData(
          getContentByArtistModel.value.totalRows,
          getContentByArtistModel.value.totalPage,
          getContentByArtistModel.value.currentPage,
          getContentByArtistModel.value.morePage);

      if (getContentByArtistModel.value.result != null &&
          getContentByArtistModel.value.result!.isNotEmpty) {
        contentDataList.addAll(getContentByArtistModel.value.result!);
        final Map<int, content.Result> postMap = {};
        contentDataList.forEach((item) => postMap[item.id ?? 0] = item);
        contentDataList.value = postMap.values.toList();
      }
    }
    isLoading.value = false;
  }

  

  // Other functions (getThreadByArtist, getNovelByArtistID, getMusicByArtistID) can be similarly converted

  void clearController() {
    avatarModel.value = AvatarModel();
    addRemoveFollowModel.value = SuccessModel();
    getContentByArtistModel.value = GetContentByArtistMdel();
    getNovelByArtistModel.value = GetContentByArtistMdel();
    getMusicByArtistModel.value = GetContentByArtistMdel();
    threadsByArtistModel.value = ThreadsListModel();
    selectedTab.value = 0;
    loading.value = false;
    contentDataList.clear();
    musicDataList.clear();
    novelDataList.clear();
    threadDataList.clear();
  }

    int _selectedTab = 0;

  musicsetLoadMore(loadMore) {
    this.loadMore = loadMore;
    notifyChildrens();
  }

  setLoadMore(loadMore) {
    this.loadMore = loadMore;
    notifyChildrens();
  }

    setTabPosition(int newTabPosition) {
    _selectedTab = newTabPosition;
    notifyChildrens();
  }

    novelsetLoadMore(loadMore) {
    this.loadMore = loadMore;
    notifyChildrens();
  }

    threadssetLoadMore(loadMore) {
    this.loadMore = loadMore;
    notifyChildrens();
  }
}


