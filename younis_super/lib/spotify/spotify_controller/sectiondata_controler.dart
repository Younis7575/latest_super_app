import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/audiosectionlistmodel.dart';
import '../model/sectionbannermodel.dart';
import '../model/sectionlistmodel.dart';
import '../webservice/apiservices.dart';

import 'package:fuodz/spotify/model/sectionlistmodel.dart' as sectiondata;

class SectionController extends GetxController {
  var sectionBannerModel = SectionBannerModel().obs;
  var sectionListModel = SectionListModel().obs;
  var audioSectionListModel = AudioSectionListModel().obs;

  var sectionListData = <sectiondata.Result>[].obs;

  var loadingBanner = false.obs;
  var loadingSection = false.obs;
  var cBannerIndex = 0.obs;
  var lastTabPosition = 0.obs;

  var totalRows = 0.obs;
  var totalPage = 0.obs;
  var currentPage = 0.obs;
  var isMorePage = false.obs;

  var loadMore = false.obs;

  Future<void> getSectionBanner(int typeId, bool isHomePage) async {
    debugPrint("getSectionBanner typeId :==> $typeId");
    debugPrint("getSectionBanner isHomePage :==> $isHomePage");

    loadingBanner = true.obs;

    sectionBannerModel.value =
        await ApiService().homesectionBanner(typeId, isHomePage);
    debugPrint("get_banner status :==> ${sectionBannerModel.value.status}");
    debugPrint("get_banner message :==> ${sectionBannerModel.value.message}");

    loadingBanner = false.obs;
  }

  void setLoadMore(bool loadMoreValue) {
    loadMore.value = loadMoreValue;
  }

  void setPodcastPaginationData(int totalRowsValue, int totalPageValue,
      int currentPageValue, bool isMorePageValue) {
    totalRows.value = totalRowsValue;
    totalPage.value = totalPageValue;
    currentPage.value = currentPageValue;
    isMorePage.value = isMorePageValue;

    debugPrint("isMorePage ++ $isMorePageValue");
    debugPrint("totalrows ++ $totalRowsValue");
    debugPrint("totalPage ++ $totalPageValue");
    debugPrint("currentPage ++ $currentPageValue");
  }

  void setTabPosition(int position) {
    lastTabPosition.value = position;
  }

  void setCurrentBanner(int index) {
    cBannerIndex.value = index;
  }

  Future<void> getSectionList(int typeId, bool isHomePage, int pageno) async {
    debugPrint("getSectionList typeId :==> $typeId");
    debugPrint("getSectionList isHomePage :==> $isHomePage");

    loadingSection.value = true;

    sectionListModel.value =
        await ApiService().sectionList(typeId, isHomePage, pageno);
    debugPrint("section_list status :==> ${sectionListModel.value.status}");
    debugPrint("section_list message :==> ${sectionListModel.value.message}");

    if (sectionListModel.value.status == 200) {
      setPodcastPaginationData(
        sectionListModel.value.totalRows ?? 0,
        sectionListModel.value.totalPage ?? 0,
        sectionListModel.value.currentPage ?? 0,
        sectionListModel.value.morePage ?? false,
      );

      if (sectionListModel.value.result != null &&
          sectionListModel.value.result!.isNotEmpty) {
        sectionListData.value.addAll(sectionListModel.value.result!);

        // Remove duplicates based on ID
        final postMap = <int, sectiondata.Result>{};
        for (var item in sectionListData) {
          postMap[item.id ?? 0] = item;
        }
        sectionListData.value = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loadingSection.value = false;
  }

  Future<void> getAudioSectionList(
      int typeId, bool isHomePage, int pageno) async {
    debugPrint("getAudioSectionList typeId :==> $typeId");
    debugPrint("getAudioSectionList isHomePage :==> $isHomePage");

    loadingSection.value = true;

    audioSectionListModel.value =
        await ApiService().audiosectionList(typeId, isHomePage, pageno);
    debugPrint(
        "Audio section_list status :==> ${audioSectionListModel.value.status}");
    debugPrint(
        "Audio section_list message :==> ${audioSectionListModel.value.message}");

    loadingSection.value = false;
  }

  setLoading(bool flagLoading) {
    loadingBanner = false.obs;
    loadingSection.value = flagLoading;
    update();
  }

  void clearProvider() {
    debugPrint("<================ clearProvider ================>");

    loadingBanner = false.obs;
    loadingSection.value = false;
    currentPage.value = 0;
    sectionListData.clear(); // Clears the list
    cBannerIndex.value = 0;
    lastTabPosition.value = 0;
  }
}
