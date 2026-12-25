
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/spotify/model/searchlistmodel.dart' as search;
import '../model/searchlistmodel.dart';
import '../webservice/apiservices.dart';

class SearcchControler extends GetxController {
  // Reactive variables
  var searchModel = SearchListModel().obs;
  var searchContentList = <search.Result>[].obs;
  var loading = false.obs;
  var isVideoClick = true.obs;
  var isShowClick = false.obs;
  var selectedIndex = 0.obs;
  var lastTabPosition = 0.obs;
  var searchTotalRows, searchTotalPage, searchCurrentPage;
  var searchIsMorePage = false.obs;

  var loadMore = false.obs;

  get totalPage => null;

  @override
  void onInit() {
    super.onInit();
    // Any initialization logic if necessary
  }

  Future<void> getSearchVideo(
      String searchText, String type, int pageNo) async {
    debugPrint("getSearchVideos searchText :==> $searchText");
    loading.value = true;

    searchModel.value =
        await ApiService().searchContent(searchText, type, pageNo);
    debugPrint("search_video status :==> ${searchModel.value.status}");
    debugPrint("search_video message :==> ${searchModel.value.message}");

    if (searchModel.value.status == 200) {
      setPodcastPaginationData(
        searchModel.value.totalRows,
        searchModel.value.totalPage,
        searchModel.value.currentPage,
        searchModel.value.morePage,
      );
      if (searchModel.value.result != null &&
          (searchModel.value.result?.length ?? 0) > 0) {
        for (var item in searchModel.value.result ?? []) {
          searchContentList.add(item ?? search.Result());
        }

        // Using a Set to ensure unique IDs
        final postMap = <int, search.Result>{};
        for (var item in searchContentList) {
          postMap[item.id ?? 0] = item;
        }
        searchContentList.assignAll(postMap.values.toList());
        debugPrint("contentList length :==> ${searchContentList.length}");
        setLoadMore(false);
      }
    }
    loading.value = false;
  }

  void setLoadMore(bool loadmore) {
    debugPrint("loadmore loadmore :==> $loadmore");
    loadMore.value = loadmore;
  }

  void setPodcastPaginationData(int? searchTotalRows, int? searchTotalPage,
      int? searchCurrentPage, bool? searchIsMorePage) {
    this.searchCurrentPage = searchCurrentPage;
    this.searchTotalRows = searchTotalRows;
    this.searchTotalPage = searchTotalPage;
    this.searchIsMorePage.value = searchIsMorePage ?? false;

    debugPrint("searchTotalRows message :==> $searchTotalRows");
    debugPrint("searchCurrentPage message :==> $searchCurrentPage");
    debugPrint("searchTotalPage message :==> $searchTotalPage");
    debugPrint("searchIsMorePage message :==> ${searchIsMorePage ?? false}");
  }

  void setLoading(bool isLoading) {
    debugPrint("setDataVisibility isLoading :==> $isLoading");
    loading.value = isLoading;
  }

  void setDataVisibility(bool isVideoVisible, bool isShowVisible) {
    debugPrint("setDataVisibility isVideoVisible :==> $isVideoVisible");
    debugPrint("setDataVisibility isShowVisible :==> $isShowVisible");
    isVideoClick.value = isVideoVisible;
    isShowClick.value = isShowVisible;
  }

  void notifyProvider() {
    update(); // Notify listeners
  }

  void MusicDetailController(int index) {
    selectedIndex.value = index;
  }

  void setTabPosition(int position) {
    lastTabPosition.value = position;
  }

  void clearProvider() {
    debugPrint("============ clearsearcontroler ============");
    searchModel.value = SearchListModel();
    searchCurrentPage = 0;
    searchContentList.clear();
    isVideoClick.value = true;
    isShowClick.value = false;
    selectedIndex.value = 0;
  }
}
