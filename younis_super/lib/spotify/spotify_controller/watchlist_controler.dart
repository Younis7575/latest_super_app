
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../model/getwishlistmodel.dart';
import '../model/successmodel.dart';
import '../utils/constant.dart';
import '../utils/utils.dart';
import '../webservice/apiservices.dart';

class WatchlistController extends GetxController {
  var watchlistModel = GetWishListModel().obs;
  var successModel = SuccessModel().obs;

  var loading = false.obs;
  var loadMore = false.obs;
  var totalRows = 0.obs;
  var totalPage = 0.obs;
  var currentPage = 0.obs;
  var isMorePage = false.obs;
  var watchDataList = <Result>[].obs;
  var selectedIndex = 0.obs;

  void MusicDetailController(int index) {
    selectedIndex.value = index;
  }

  Future<void> getWatchlist(String contentType, int pageNo) async {
    debugPrint("getWatchlist userID :==> ${Constant.userID}");
    loading.value = true;

    watchlistModel.value = await ApiService().watchlist(contentType, pageNo);
    if (watchlistModel.value.status == 200) {
      setContentDataPaginationData(
        watchlistModel.value.totalRows,
        watchlistModel.value.totalPage,
        watchlistModel.value.currentPage,
        watchlistModel.value.morePage,
      );

      if (watchlistModel.value.result != null &&
          (watchlistModel.value.result?.length ?? 0) > 0) {
        for (var item in watchlistModel.value.result!) {
          watchDataList.add(item);
        }

        final Map<int, Result> postMap = {};
        watchDataList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        watchDataList.value = postMap.values.toList();
        loadMore.value = false;
      }
    }

    debugPrint("get_bookmark_video status :==> ${watchlistModel.value.status}");
    debugPrint(
        "get_bookmark_video message :==> ${watchlistModel.value.message}");

    loading.value = false;
  }

  void setContentDataPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage.value = currentPage ?? 0;
    this.totalRows.value = totalRows ?? 0;
    this.totalPage.value = totalPage ?? 0;
    this.isMorePage.value = isMorePage ?? false;
  }

  Future<void> setBookMark(
      BuildContext context, int position, String videoType, int videoId) async {
    loading.value = true;
    debugPrint("setBookMark videoType :==> $videoType");
    debugPrint("setBookMark videoId :==> $videoId");
    debugPrint(
        "watchlistModel videoId :==> ${(watchDataList[position].id ?? 0)}");

    if ((watchDataList[position].isBookmark ?? 0) == 0) {
      watchDataList[position].isBookmark = 1;
      Utils.showSnackbar(context, "success", "addwatchlistmessage", true);
    } else {
      watchDataList[position].isBookmark = 0;
      watchDataList.removeAt(position);
      Utils.showSnackbar(context, "success", "removewatchlistmessage", true);
    }

    loading.value = false;
    getAddBookMark(videoType, videoId);
  }

  Future<void> getAddBookMark(String videoType, int videoId) async {
    debugPrint("getAddBookMark videoType :==> $videoType");
    debugPrint("getAddBookMark videoId :==> $videoId");

    successModel.value =
        await ApiService().addRemoveBookmark(videoType, videoId);
    debugPrint("add_remove_bookmark status :==> ${successModel.value.status}");
    debugPrint(
        "add_remove_bookmark message :==> ${successModel.value.message}");
  }

  void clearProvider() {
    debugPrint("<================ clearProvider ================>");
    watchlistModel.value = GetWishListModel();
    successModel.value = SuccessModel();
    selectedIndex.value = 0;
    watchDataList.clear();
  }

  void setLoading(bool isLoading) {
    loading.value = isLoading;
  }

  void setLoadMore(bool loadMore) {
    this.loadMore.value = loadMore;
  }
}
