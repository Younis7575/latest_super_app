


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/spotify/model/sectionlistmodel.dart' as section;

import '../model/sectionlistmodel.dart';
import '../webservice/apiservices.dart';

class MusicController extends GetxController {
  var sectionListModel = SectionListModel().obs;

  var loading = false.obs;
  var tabIndex = 0.obs;
  var count = 0.obs;
  var podcastListHeight = 0.0.obs;

  /* Section List Field */
  var sectionList = <section.Result>[].obs;
  var sectionLoading = false.obs;
  var sectionLoadMore = false.obs;
  var sectionTotalRows = 0.obs;
  var sectionTotalPage = 0.obs;
  var sectionCurrentPage = 0.obs;
  var sectionIsMorePage = false.obs;

  /* Get PlayList Field */
  var playlistTotalRows = 0.obs;
  var playlistTotalPage = 0.obs;
  var playlistCurrentPage = 0.obs;
  var playlistMorePage = false.obs;
  var playlistLoading = false.obs;
  var playlistLoadMore = false.obs;
  var playlistId = "".obs;
  var playlistPosition = 0.obs;
  var isSelectPlaylist = false.obs;
  var isType = 0.obs;

  void setLoading(bool isLoading) {
    sectionLoading.value = isLoading;
  }

  /* SectionList Api */
  Future<void> getSectionList( isHomeScreen, String contentType, int pageNo) async {
    sectionLoading.value = true;
    try {
      sectionListModel.value = await ApiService().musicsectionList(isHomeScreen, contentType, pageNo);
    } catch (e) {
      debugPrint('Music: $e'); // the page then says that there is nothing, instead of loading forever
    }

    if (sectionListModel.value.status == 200) {
      setSectionPaginationData(
        sectionListModel.value.totalRows,
        sectionListModel.value.totalPage,
        sectionListModel.value.currentPage,
        sectionListModel.value.morePage,
      );

      if (sectionListModel.value.result != null && (sectionListModel.value.result?.length ?? 0) > 0) {
        debugPrint("followingModel length :==> ${(sectionListModel.value.result?.length ?? 0)}");
        debugPrint('Now on page ==========> ${sectionCurrentPage.value}');

        for (var item in sectionListModel.value.result!) {
          sectionList.add(item);
        }

        // Remove duplicates
        final Map<int, section.Result> postMap = {};
        sectionList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        sectionList.value = postMap.values.toList();
        debugPrint("followFollowingList length :==> ${(sectionList.length)}");
        setSectionLoadMore(false);
      }
    }
    sectionLoading.value = false;
  }

  void setSectionPaginationData(int? totalRows, int? totalPage, int? currentPage, bool? morePage) {
    sectionTotalRows.value = totalRows ?? 0;
    sectionTotalPage.value = totalPage ?? 0;
    sectionCurrentPage.value = currentPage ?? 0;
    sectionIsMorePage.value = morePage ?? false;
  }

  void setSectionLoadMore(bool loadMore) {
    sectionLoadMore.value = loadMore;
  }

  void setPlaylistPaginationData(int? totalRows, int? totalPage, int? currentPage, bool? morePage) {
    playlistTotalRows.value = totalRows ?? 0;
    playlistTotalPage.value = totalPage ?? 0;
    playlistCurrentPage.value = currentPage ?? 0;
    playlistMorePage.value = morePage ?? false;
  }

  void setPlaylistLoadMore(bool loadMore) {
    playlistLoadMore.value = loadMore;
  }

  void selectPlaylist(int index, String isPlaylistId, bool isSelect) {
    playlistPosition.value = index;
    playlistId.value = isPlaylistId;
    isSelectPlaylist.value = isSelect;
    debugPrint("reasonId===> ${playlistId.value}");
  }

  /* isType == 1 ==>  Public Playlist */
  /* isType == 2 ==>  Private Playlist */
  void selectPrivacy({required int type}) {
    isType.value = type;
  }

  void changeTab(int index) {
    tabIndex.value = index;
  }

  void clearTab() {
    sectionList.clear();
    sectionListModel.value = SectionListModel();
  }

  void clearController() {
    sectionListModel.value = SectionListModel();

    loading.value = false;
    tabIndex.value = 0;
    count.value = 0;

    /* Section List Field */
    sectionList.clear();
    sectionLoading.value = false;
    sectionLoadMore.value = false;
    sectionTotalRows.value = 0;
    sectionTotalPage.value = 0;
    sectionCurrentPage.value = 0;
    sectionIsMorePage.value = false;

    /* Get PlayList Field */
    playlistTotalRows.value = 0;
    playlistTotalPage.value = 0;
    playlistCurrentPage.value = 0;
    playlistMorePage.value = false;
    playlistLoading.value = false;
    playlistLoadMore.value = false;
    playlistId.value = "";
    playlistPosition.value = 0;
    isSelectPlaylist.value = false;
    isType.value = 0;
  }

  void clearPlaylistData() {
    /* Get PlayList Field */
    playlistTotalRows.value = 0;
    playlistTotalPage.value = 0;
    playlistCurrentPage.value = 0;
    playlistMorePage.value = false;
    playlistLoading.value = false;
    playlistLoadMore.value = false;
    isSelectPlaylist.value = false;
    playlistId.value = "";
    playlistPosition.value = 0;
    isType.value = 0;
  }

  void changeMusicTab(String s) {}
}
